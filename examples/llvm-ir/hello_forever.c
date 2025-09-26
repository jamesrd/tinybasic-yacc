#include<stdio.h>
int main() {
	int k;
_5:
	printf("Hello World!\n");
_10:
	k = 1;
_20:
	k = k + 1;
_30:
	printf("%d\n", k);
_40:
	goto _10;
}
