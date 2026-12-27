/* [dump_env](https://github.com/vjorma/dump_env)
 *
 * Copyright (c) 2026 Ville Jorma
 * SPDX-License-Identifier: MIT
 */
#include <stdio.h>
#include <stdlib.h>

extern char	**environ;

int	main(void)
{
	FILE	*fp;
	char	**env;

	fp = fopen("/tmp/env_dump.txt", "w");
	if (!fp)
		return (EXIT_FAILURE);
	env = environ;
	while (*env != NULL)
	{
		fprintf(fp, "%s\n", *env);
		++env;
	}
	fclose(fp);
	return (EXIT_SUCCESS);
}
