# Build the manuscript in build/ so the auxiliary files stay out of the repository root.
# The PDF is copied back to the root after every successful build, because the PDFs are versioned there.
# Kept free of shell commands and Unix-only syntax so that it behaves the same on Windows (TeX Live or MiKTeX) and
# from any editor that runs latexmk, not only from ./build.sh.
use File::Copy;

$pdf_mode = 1;
$out_dir = 'build';

# 'internal' runs a Perl sub instead of a shell, so no `cp` (absent on Windows). latexmk treats the return value as
# an exit status: 0 is success.
$success_cmd = 'internal copy_pdf_to_root %Z%R.pdf %R.pdf';
sub copy_pdf_to_root {
    my ($from, $to) = @_;
    return 0 if copy($from, $to);
    warn "latexmkrc: could not copy $from to $to: $!\n";
    return 1;
}

# The Springer class and its bibliography styles live in templates/springer/, so that vendor files stay out of the
# project root. Setting the search paths here rather than in the shell means every caller finds them: the editor,
# ./build.sh and a bare `latexmk`. $search_path_separator is latexmk's own: ':' on Unix, ';' on Windows.
my $sep = $search_path_separator;
$ENV{'TEXINPUTS'} = ".//$sep./templates/springer//$sep" . ($ENV{'TEXINPUTS'} // '');
$ENV{'BSTINPUTS'} = ".//$sep./templates/springer/bst//$sep" . ($ENV{'BSTINPUTS'} // '');
$ENV{'BIBINPUTS'} = ".//$sep" . ($ENV{'BIBINPUTS'} // '');
