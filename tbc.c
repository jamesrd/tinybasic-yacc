#include "tinybasic.h"
#include "y.tab.h"
#include <stdio.h>
#include <unistd.h>

extern int yyparse(void);

FILE *outf;

int ex(nodeType *p) {
  if (!p) {
    fprintf(stderr, "ex(nodeType *p): Null pointer");
    return 0;
  }
  switch (p->type) {
  case typeCon:
    fprintf(outf, "%d", p->con.value);
    break;
  case typeStr:
    fprintf(outf, "%s", p->str.value);
    break;
  case typeId:
    fprintf(outf, "%c", p->id.i + 'a');
    break;
  case typeOpr:
    switch (p->opr.oper) {
    case 'l':
      fprintf(outf, "_%d:;\n", p->opr.op[0]->con.value);
      ex(p->opr.op[1]);
      break;
    case LET:
      fprintf(outf, "\tint ");
      ex(p->opr.op[0]);
      fprintf(outf, " = ");
      ex(p->opr.op[1]);
      fprintf(outf, ";\n");
      break;
    case PRINT:
      fprintf(outf, "\tprintf(\"");
      switch (p->opr.op[0]->type) {
      case typeStr:
        ex(p->opr.op[0]);
        fprintf(outf, "\\n\"");
        break;
      case typeCon:
      case typeId:
        fprintf(outf, "%%d\\n\", ");
        ex(p->opr.op[0]);
        break;
      default:
        fprintf(outf, "\\n\"");
      }
      fprintf(outf, ");\n");
      break;
    default:
      fprintf(outf, "unimplemented operator %d\n", p->opr.oper);
    }
    break;
  }

  return 0;
}

int startParsing() {
  fprintf(outf, "#include<stdio.h>\nint main() {\n");
  return yyparse();
}
void done() {
  printf("}\n");
  if (outf != stdout) {
    fclose(outf);
  }
}
