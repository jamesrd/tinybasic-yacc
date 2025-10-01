#include "tinybasic.h"
#include "y.tab.h"
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

extern int yyparse(void);
int ex(nodeType *p);

int usedSym[26];
lineList *startLine;
lineList *tailLine;
int lineCount;

FILE *outf;

void exInput(nodeType *p) {
  switch (p->type) {
  case typeId:
    fprintf(outf, "\tscanf(\"%%d\", &");
    ex(p);
    fprintf(outf, ");\n");
    break;
  case typeOpr:
    if (p->opr.oper == 'v') {
      for (int i = 0; i < p->opr.nops; i++) {
        exInput(p->opr.op[i]);
      }
    } else {
      fprintf(stderr, "Don't know how to handle %d in var_lsit\n", p->opr.oper);
    }
    break;
  default:
    fprintf(stderr, "Cannot handle type %d\n", p->type);
  }
}

void exPrint(nodeType *p) {
  switch (p->type) {
  case typeId:
    fprintf(outf, "\tprintf(\"%%d\", ");
    ex(p);
    fprintf(outf, ");\n");
    break;
  case typeStr:
    fprintf(outf, "\tprintf(\"%%s\", \"");
    ex(p);
    fprintf(outf, "\");\n");
    break;
  case typeOpr:
    if (p->opr.oper == 'f') {
      for (int i = 0; i < p->opr.nops; i++) {
        exPrint(p->opr.op[i]);
      }
    } else {
      fprintf(outf, "\tprintf(\"%%d\", ");
      ex(p);
      fprintf(outf, ");\n");
    }
    break;

  default:
    fprintf(stderr, "exprint can't handle type %d\n", p->type);
  }
}

int ex(nodeType *p) {
  int symId;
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
      fprintf(outf, "_%d:\n", p->opr.op[0]->con.value);
      ex(p->opr.op[1]);
      break;
    case LET:
      symId = p->opr.op[0]->id.i;
      fprintf(outf, "\t");
      if (usedSym[symId] == 0) {
        fprintf(outf, "int ");
        usedSym[symId] = 1;
      }
      ex(p->opr.op[0]);
      fprintf(outf, " = ");
      ex(p->opr.op[1]);
      fprintf(outf, ";\n");
      break;
    case '+':
    case '-':
    case '*':
    case '/':
      fprintf(outf, "(");
      ex(p->opr.op[0]);
      fprintf(outf, " %c ", p->opr.oper);
      ex(p->opr.op[1]);
      fprintf(outf, ")");
      break;
    case UMINUS:
      fprintf(outf, "-");
      ex(p->opr.op[0]);
      break;
    case GOTO:
      fprintf(outf, "\tgoto _");
      ex(p->opr.op[0]);
      fprintf(outf, ";\n");
      break;
    case PRINT:
      exPrint(p->opr.op[0]);
      fprintf(outf, "\tprintf(\"\\n\");\n");
      break;
    case END:
      fprintf(outf, "\texit(0);\n");
      break;
    case IF:
      fprintf(outf, "\tif(");
      ex(p->opr.op[0]);
      fprintf(outf, ") {\n\t");
      ex(p->opr.op[1]);
      fprintf(outf, "\t}\n");
      break;
    case 'c':
      ex(p->opr.op[0]);
      ex(p->opr.op[1]);
      ex(p->opr.op[2]);
      break;
    case '>':
    case '<':
      fprintf(outf, " %c ", p->opr.oper);
      break;
    case GE:
      fprintf(outf, " >= ");
      break;
    case LE:
      fprintf(outf, " <= ");
      break;
    case EQ:
      fprintf(outf, " == ");
      break;
    case NEQ:
      fprintf(outf, " != ");
      break;
    case INPUT:
      exInput(p->opr.op[0]);
      break;
    default:
      fprintf(outf, "unimplemented operator %d\n", p->opr.oper);
    }
    break;
  }

  return 0;
}

int addVariable(int v) {
  usedSym[v] = 1;
  return 1;
}

int addLine(nodeType *p) {
  if (p->type != typeOpr || p->opr.oper != 'l')
    return 0;
  lineList *le = malloc(sizeof(lineList));
  line *l = malloc(sizeof(line));
  le->line = l;
  l->num = p->opr.op[0]->con.value;
  l->node = p;

  if (tailLine) {
    tailLine->next = le;
  } else if (!startLine) {
    lineCount = 0;
    startLine = le;
  }
  tailLine = le;
  lineCount++;

  return 1;
}

int compareLines(const void *a, const void *b) {
  const line *al = *(const line **)a;
  const line *bl = *(const line **)b;
  return al->num - bl->num;
}

int startParsing() {
  for (int i = 0; i < 26; i++) {
    usedSym[i] = 0;
  }
  return yyparse();
}

void done() {
  line *allLines[lineCount];
  fprintf(outf, "#include<stdio.h>\n#include<stdlib.h>\nint main() {\n");
  for (int i = 0; i < 26; i++) {
    if (usedSym[i] != 0) {
      fprintf(outf, "\tint %c;\n", i + 'a');
    }
  }
  lineList *nl = startLine;
  lineList *pl;
  int li = 0;
  while (nl) {
    allLines[li] = nl->line;
    pl = nl;
    nl = nl->next;
    li++;
    free(pl);
  }
  qsort(allLines, lineCount, sizeof(line *), compareLines);
  for (int i = 0; i < lineCount; i++) {
    ex(allLines[i]->node);
    free(allLines[i]);
  }
  fprintf(outf, "}\n");
  if (outf != stdout) {
    fclose(outf);
  }
}
