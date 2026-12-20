"""Member 4 post-audit checks. Run from repository root on isolated SQL Server only.
Uses actual production SQL, not frozen copies. No external Python dependencies.
"""
import pathlib, re, subprocess, sys, tempfile
ROOT = pathlib.Path.cwd()
DB = 'Scene42_M4_Test'
Q = (ROOT/'sql/crew_equipment_queries.sql').read_text(encoding='utf-8-sig')
V = (ROOT/'sql/crew_equipment_validation.sql').read_text(encoding='utf-8-sig')
DDL = (ROOT/'sql/04_crew_equipment_availability.sql').read_text(encoding='utf-8-sig')
DATA = (ROOT/'data/crew_equipment_data.sql').read_text(encoding='utf-8-sig')
GUARD = "IF DB_NAME() <> N'Scene42_M4_Test' OR @@TRANCOUNT <> 0 THROW 50590, 'Unsafe audit context', 1;\n"

def run(sql, error=None):
    with tempfile.TemporaryDirectory() as tmp:
        p = pathlib.Path(tmp)/'check.sql'; p.write_text(GUARD+sql, encoding='utf-8')
        r = subprocess.run(['sqlcmd','-S','localhost','-E','-C','-b','-d',DB,'-W','-h','-1','-s','|','-i',str(p)],capture_output=True,text=True,errors='replace')
    out = r.stdout+'\n'+r.stderr
    if error is not None:
        if r.returncode == 0 or not re.search(r'\bMsg\s+'+str(error)+r'\b',out): raise RuntimeError(out)
    elif r.returncode != 0: raise RuntimeError(out)
    return [tuple(x.strip() for x in line.split('|')) for line in r.stdout.splitlines() if '|' in line]

def check(label, condition):
    if not condition: raise AssertionError(label)
    print('PASS: '+label,flush=True)

def qparams(actor, start, end):
    result=Q
    for name,val in [('actor_id',actor),('window_from',start),('window_to',end)]:
        result,n=re.subn(r'(DECLARE\s+@'+name+r'\s+\w+\s*=\s*)[^;]+;',lambda m:m[1]+val+';',result,flags=re.I)
        if n!=1: raise ValueError('Parameter declaration changed: '+name)
    return result

def qrows(rows): return [r for r in rows if len(r)==8 and r[0].isdigit()]
def q6rows(rows): return [r for r in rows if len(r)==10 and r[0] in ('CREW','EQUIPMENT')]
def vrows(rows): return [r for r in rows if len(r) in (4,5) and r[0].isdigit()]


def snapshot():
    tables={'script':1,'scene':20,'character':15,'actor':17,'cast_assignment':18,'scene_character':48,'location':8,'permit':10,'shooting_day':15,'call_sheet':10,'location_travel':10,'scene_schedule':17,'crew_role':10,'crew_member':15,'crew_assignment':30,'equipment':15,'equipment_booking':30,'actor_availability':15,'crew_availability':15}
    rows=run('SET NOCOUNT ON;\n'+' UNION ALL '.join("SELECT '"+t+"', COUNT(*) FROM scene42.["+t+"]" for t in tables)+';')
    actual={r[0]:int(r[1]) for r in rows if len(r)==2 and r[0] in tables}
    if actual!=tables: raise AssertionError(str(actual))
    return actual

def main():
    print('Member 4 post-audit checks | actual SQL Server production scripts',flush=True)
    print(run("SET NOCOUNT ON; SELECT CONVERT(varchar(30),SYSDATETIME(),126),DB_NAME(),SERVERPROPERTY('ProductVersion');"))
    before=snapshot()
    check('A01 baseline 19 table counts / 319 records',sum(before.values())==319)
    base=run(Q); a=qrows(base); b=q6rows(base)
    check('A02 actual Q4 baseline',len(a)==20 and len({r[0] for r in a})==20 and any(r[0]=='13' and r[5]=='BLOCKED_PARTIALLY_MULTI_PART' for r in a) and any(r[0]=='16' and r[6]=='1' for r in a) and any(r[0]=='19' and r[5]=='UNSCHEDULED_REQUIRES_ACTOR' for r in a) and sum(r[7]=='1' for r in a)==3)
    check('A03 actual Q6 baseline',len(b)==15 and sum(r[0]=='CREW' for r in b)==7 and sum(r[7]=='SAME_LOCATION_MULTI_PART_USE' for r in b)==8 and sum(r[7]=='MULTI_LOCATION_TRAVEL_RECORDED' for r in b)==7 and sum(r[8]=='1' for r in b)==8)
    for label,actor,start,end,err in [('A04 NULL','NULL',"'20261217'","'20261218'",50431),('A05 unknown actor','-1',"'20261217'","'20261218'",50432),('A06 reversed dates','1',"'20261218'","'20261217'",50430)]:
        run(qparams(actor,start,end),err); check(label+' actual Q4 guard',True)
    a17=qrows(run(qparams('17',"'20261210'","'20261224'")))
    check('A07 duplicate-name actor independent',len(a17)==20 and all(r[2]=='0' for r in a17) and sum(r[7]=='1' for r in a17)==4)
    # Split only at actual PRINT boundaries; execute exact validation statements separately.
    chunks=re.split(r"(?m)^PRINT 'V-[^\n]+;\s*",V)
    if len(chunks)!=4: raise ValueError('Validation file layout changed')
    def vals(prefix=''):
        return [vrows(run('SET NOCOUNT ON;\n'+prefix+c+('\nROLLBACK TRANSACTION;' if prefix else ''))) for c in chunks[1:]]
    baseline=vals(); check('A08 actual validation 14/12/8',list(map(len,baseline))==[14,12,8])
    prefix="BEGIN TRANSACTION; INSERT INTO scene42.actor_availability(actor_id,unavailable_from,unavailable_to,reason) VALUES(1,'20300101','20300103',NULL),(1,'20300102','20300104',NULL); INSERT INTO scene42.crew_availability(crew_member_id,unavailable_from,unavailable_to,reason) VALUES(1,'20300101','20300101',NULL);\n"
    check('A09 NULL reasons and out-of-range overlaps',vals(prefix)==baseline)
    run('BEGIN TRANSACTION; INSERT INTO scene42.crew_role(role_name) VALUES(NULL); ROLLBACK TRANSACTION;',515); check('A10 NOT NULL rejected',True)
    changed=q6rows(run('BEGIN TRANSACTION; DELETE FROM scene42.location_travel WHERE from_location_id=1 AND to_location_id=6;\n'+Q+'\nROLLBACK TRANSACTION;'))
    missing={(r[0],r[1],r[3]) for r in changed if r[7]=='MULTI_LOCATION_NO_TRAVEL_RECORD'}
    check('A11 actual Q6 missing directional travel',missing=={('CREW','1','2026-12-10'),('EQUIPMENT','11','2026-12-10')})
    prefix="BEGIN TRANSACTION; INSERT INTO scene42.scene_schedule(scene_id,day_id,location_id,part_no,shoot_order) VALUES(2,1,1,2,4); DECLARE @probe_id int=CONVERT(int,SCOPE_IDENTITY()); INSERT INTO scene42.equipment_booking(equipment_id,schedule_id) VALUES(3,2),(3,@probe_id);\n"
    check('A12 actual V-BR07 same-scene reuse',vals(prefix)[2]==baseline[2])
    probe=q6rows(run(prefix+Q+'\nROLLBACK TRANSACTION;'))
    check('A13 actual Q6 same-scene reuse',any(r[0]=='EQUIPMENT' and r[1]=='3' and r[3]=='2026-12-10' and r[4:7]==('2','1','1') and r[8]=='0' for r in probe))
    run(DDL,50412); check('A14 actual DDL rerun rejected',True)
    run(DATA,50421); check('A15 actual loader rerun rejected',True)
    check('A16 restored counts and production outputs',snapshot()==before and qrows(run(Q))==qrows(base) and q6rows(run(Q))==b and vals()==baseline)
    print('16 passed, 0 failed. Identity counters may advance; counts and query results are not full database equivalence.')

if __name__=='__main__':
    try: main()
    except Exception as exc:
        print('FAIL:',exc,file=sys.stderr); sys.exit(1)
