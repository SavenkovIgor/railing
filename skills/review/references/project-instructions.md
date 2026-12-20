# Project and user instructions

Find every instruction file of the project and of the user whose `applyTo` matches a changed
file. Skip the files of this plugin: a check of their own owns them. Skip a file whose rules
describe how the agent works, such as how it commits, calls tools, or answers, and not what a
file holds.

Check each changed file that a remaining file matches against every rule of that file. If no
file remains, skip this check in silence.
