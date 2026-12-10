import os
import sys

# The papertools package lives in scripts/; make it importable as `papertools.<module>`
sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "scripts"))
