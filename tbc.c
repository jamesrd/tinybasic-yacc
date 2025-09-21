#include "tinybasic.h"
#include "y.tab.h"
#include <stdio.h>

int ex(nodeType *p) {
  if (!p)
    return 0;

  switch (p->type) {
  default:
    printf("unimplemented\n");
  }

  return 0;
}
