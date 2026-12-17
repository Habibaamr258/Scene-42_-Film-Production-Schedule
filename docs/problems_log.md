<!-- Records project issues, challenges, and their solutions. -->
# Scene 42 — Problems Faced Log (Member 6)

Date of the work: 2026-12-17. Environment: Windows, Microsoft SQL Server Express (instance `.\SQLEXPRESS`), `sqlcmd` and SSMS.
These problems happened while building the one-command rebuild (`run_all.bat`, `sql\run_all.sql`) and the saved query outputs.

## Problem 1 — `:r` could not find the SQL files

- **What went wrong:** Running `sql\run_all.sql` gave: `A fatal scripting error occurred. Cannot find directory in the path specified for ":r" command.`
- **Why:** The file includes the other scripts with relative paths such as `:r sql\01_skeleton.sql`. The `:r` command looks for the file starting from the folder where the tool is running, not from the folder where `run_all.sql` is saved. In SSMS (SQLCMD Mode) that folder is not the repository root, so `sql\` was not found.
- **How I fixed it:** For testing I first wrote full paths (`C:\Users\...\sql\...`), which worked but cannot be committed, because it only works on my computer. For the final solution the script is started only from the repository root, either by `run_all.bat` (which does `cd /d "%~dp0"` first) or with `sqlcmd -i sql\run_all.sql` from the root folder. The relative paths stay in the repository.
- **What I learned:** A script that includes other files must be started from a known folder. Never commit paths that contain a personal user name.

## Problem 2 — `run_all.bat` printed `[FAILED]` for steps that worked, and no outputs were saved

- **What went wrong:** The build stopped at the first step. The screen showed `[FAILED] Create database Scene42 (if missing)` and the final message `RESULT: FAILED`. The `outputs` files were not created and the log was incomplete.
- **Why:** The step message contained a closing bracket `)` ("(if missing)"). My `:check` routine printed the message inside an `if ( ... ) else ( ... )` block, and in a batch file the `)` inside the text closes the block too early. After that the lines ran in the wrong place and `FAILED=1` was set even though `sqlcmd` had succeeded. Because `FAILED` was set, the script jumped to the end before running any query.
- **How I fixed it:** I removed brackets from the messages and rewrote `:check` with `goto` labels (`:check_fail`) instead of an `if/else` block. I also added a connection test step, a fallback when this `sqlcmd` does not accept `-C`, and the printing of the last log lines and the first `Msg` error when a step fails.
- **What I learned:** In batch files, special characters in text can change the program flow. Avoid brackets in messages inside blocks, and test the failure path as well as the success path.

## Problem 3 — Red text in SSMS on `:r` and `:on error exit`

- **What went wrong:** When I opened the run script in SSMS, the `:r` and `:on error exit` lines were red, and normal queries showed red underlines under table names.
- **Why:** These lines are `sqlcmd` commands, not T-SQL, and SSMS only understands them when **Query → SQLCMD Mode** is switched on. The red underlines under table names came from IntelliSense: the database was not selected (`master` was active) or the tables had not been created yet.
- **How I fixed it:** I switched on SQLCMD Mode, selected `Scene42` in the database list, and used the Messages tab to see if there was a real error. For the final build I use `run_all.bat`, which does not need SSMS.
- **What I learned:** Red text in the editor is not always an error. The Messages tab shows the real result.

## Final result

After the fixes, `run_all.bat` ran from the repository root and every step returned `[OK]`: connection, database creation, full build, Q1–Q9 saved in `outputs\`, and the constraint demo. The log is in `logs\run_log.txt`.
