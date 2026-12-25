#!/bin/bash
set -e

# The spaCy model is installed in the image. gensim and nltk download their data
# to the user's home on first load (see load_nlp_model) and reuse it afterwards.

# publish app
exec python /usr/src/app/index.py
