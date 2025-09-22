#include "tinybasic.h"
#include "y.tab.h"
#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

extern FILE *yyin;
extern FILE *outf;

int startParsing();

/* Common methods to move out */
void setInputFile(char *name) {
  FILE *f = fopen(name, "r");
  if (!f) {
    fprintf(stderr, "Could not open input '%s': %s\n", name, strerror(errno));
    exit(1);
  }
  yyin = f;
}

void setParseOutputFile(char *name) {
  FILE *f = fopen(name, "w");
  if (!f) {
    fprintf(stderr, "Could not open output '%s': %s\n", name, strerror(errno));
    exit(1);
  }
  outf = f;
}

void setupOpts(int argc, char **argv) {
  char c;
  while ((c = getopt(argc, argv, "wo:")) != -1) {
    switch (c) {
    case 'w':
      showWarnings = 1;
      break;
    case 'o':
      setParseOutputFile(optarg);
      break;
    }
  }

  for (; optind < argc; optind++) {
    setInputFile(argv[optind]);
  }
}

int main(int argc, char **argv) {
  outf = stdout;
  setupOpts(argc, argv);
  return startParsing();
}
