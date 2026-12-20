"""Isolated M4 guard/failure tests. Creates a NEW database; never drops a database.
Run from member-4 repository root. Requires sqlcmd and Git; uses pinned upstream commits.
"""
import pathlib, subprocess, tempfile, re, sys, uuid
DB='Scene42_M4_GuardTest_'+uuid.uuid4().hex[:12]
ROOT=pathlib.Path.cwd()
DDL=(ROOT/'sql/04_crew_equipment_availability.sql').read_text(encoding='utf-8-sig')
DATA=(ROOT/'data/crew_equipment_data.sql').read_text(encoding='utf-8-sig')
TABLES=['crew_role','crew_member','crew_assignment','equipment','equipment_booking','actor_availability','crew_availability']

def run(sql, *, db=DB, err=None):
    if db==DB:
        sql=f"IF DB_NAME() <> N'{DB}' THROW 50590, 'Unsafe database', 1;\nGO\n"+sql
    with tempfile.TemporaryDirectory() as td:
        p=pathlib.Path(td)/'test.sql'; p.write_text(sql,encoding='utf-8')
        r=subprocess.run(['sqlcmd','-S','localhost','-E','-C','-b','-d',db,'-W','-h','-1','-s','|','-i',str(p)],capture_output=True,text=True,errors='replace')
    out=r.stdout+'\n'+r.stderr
    if err is None and r.returncode!=0: raise RuntimeError(out)
    if err is not None and (r.returncode==0 or not re.search(r'\bMsg\s+'+str(err)+r'\b',out)): raise RuntimeError(out)
    return [x.strip() for x in r.stdout.splitlines() if x.strip()]

def git(ref,path):
    return subprocess.check_output(['git','show',ref+':'+path],cwd=ROOT).decode('utf-8-sig')

def scalar(sql):
    return int(run('SET NOCOUNT ON; '+sql)[0])

def table_count():
    return scalar("SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID('scene42');")

def m4_counts():
    return run('SET NOCOUNT ON; '+' UNION ALL '.join("SELECT '"+t+"',COUNT(*) FROM scene42.["+t+"]" for t in TABLES))

def inject(source, anchor, addition):
    if source.count(anchor)!=1: raise RuntimeError('Injection anchor changed: '+anchor)
    return source.replace(anchor,addition+'\n'+anchor,1)

def check(label, condition):
    if not condition: raise AssertionError(label)
    print('PASS: '+label,flush=True)

def main():
    if subprocess.check_output(['git','branch','--show-current'],text=True).strip()!='member-4': raise RuntimeError('Wrong branch')
    deps=[git('fc3da54','sql/01_skeleton.sql'),git('fc3da54','sql/02_script_cast.sql'),git('a54665d','sql/03_locations_schedule.sql'),git('fc3da54','data/script_cast_data.sql'),git('a54665d','data/locations_schedule_data.sql')]
    # Refuse existing DB rather than deleting or reusing it.
    run(f"IF DB_ID(N'{DB}') IS NOT NULL THROW 50591, 'Guard database already exists; do not reuse it.', 1;\nGO\nCREATE DATABASE [{DB}];",db='master')
    print(run("SET NOCOUNT ON; SELECT CONVERT(varchar(30),SYSDATETIME(),126),DB_NAME(),SERVERPROPERTY('ProductVersion');"),flush=True)
    run(deps[0]); run(DDL,err=50410)
    check('A17 missing upstream dependency rejected',table_count()==0)
    for s in deps[1:]: run(s)
    check('A18 upstream baseline',table_count()==12 and scalar('SELECT COUNT(*) FROM scene42.scene_schedule;')==17)
    # Inject runtime failure into a TEMPORARY copy only, after all CREATE statements.
    run(inject(DDL,'    COMMIT TRANSACTION;',"    THROW 50592, 'Injected DDL failure', 1;"),err=50592)
    check('A19 DDL failure rolled back all M4 tables',table_count()==12)
    run(DDL); check('A20 clean DDL retry',table_count()==19)
    empty=m4_counts()
    if any(not x.endswith('|0') for x in empty) or len(empty)!=7: raise AssertionError(empty)
    # Alter a schedule field in this disposable database; restore it before retry.
    run('UPDATE scene42.scene_schedule SET shoot_order=99 WHERE schedule_id=1;')
    run(DATA,err=50420)
    check('A21 upstream contract mismatch rejected',m4_counts()==empty)
    run('UPDATE scene42.scene_schedule SET shoot_order=1 WHERE schedule_id=1;')
    # Force failure while IDENTITY_INSERT is ON, after first table insert.
    broken=inject(DATA,'    SET IDENTITY_INSERT scene42.crew_role OFF;',"    THROW 50593, 'Injected loader failure', 1;")
    run(broken,err=50593)
    check('A22 loader failure rolled back inserted rows',m4_counts()==empty)
    run(DATA)
    expected=[10,15,30,15,30,15,15]
    check('A23 clean loader retry',m4_counts()==[f'{t}|{n}' for t,n in zip(TABLES,expected)])
    print('7 passed, 0 failed. Disposable database retained: '+DB,flush=True)

if __name__=='__main__':
    try: main()
    except Exception as exc: print('FAIL:',exc,file=sys.stderr); sys.exit(1)
