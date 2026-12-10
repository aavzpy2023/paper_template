"""papertools: the pieces a pipeline step uses to hand its results to the manuscript.

latex.py turns computed values into LaTeX macros and opens and closes full-width tables. Its functions take values
and return strings: they read and write no files, so a step decides where the output goes, and they assume no
journal or document class.
"""
