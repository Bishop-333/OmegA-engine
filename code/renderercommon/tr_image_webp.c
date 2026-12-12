/*
===========================================================================
Copyright (C) 1999-2005 Id Software, Inc.

This file is part of Quake III Arena source code.

Quake III Arena source code is free software; you can redistribute it
and/or modify it under the terms of the GNU General Public License as
published by the Free Software Foundation; either version 2 of the License,
or (at your option) any later version.

Quake III Arena source code is distributed in the hope that it will be
useful, but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with Quake III Arena source code; if not, write to the Free Software
Foundation, Inc., 51 Franklin St, Fifth Floor, Boston, MA  02110-1301  USA
===========================================================================
*/

#include "../qcommon/q_shared.h"
#include "../renderercommon/tr_public.h"

#include <webp/decode.h>

void R_LoadWEBP( const char *name, byte **pic, int *width, int *height )
{
	int w, h;
	size_t numPixels;
	union {
		byte *b;
		void *v;
	} buffer;
	byte *webp_rgba;
	int length;

	*pic = NULL;

	if ( width )
		*width = 0;
	if ( height )
		*height = 0;

	//
	// load the file
	//
	length = ri.FS_ReadFile( (char *)name, &buffer.v );
	if ( !buffer.b || length < 0 ) {
		return;
	}

	if ( !WebPGetInfo( buffer.b, (size_t)length, &w, &h ) ) {
		ri.FS_FreeFile( buffer.v );
		return;
	}

	numPixels = (size_t)w * (size_t)h * 4;
	webp_rgba = ri.Malloc( numPixels );

	if ( !WebPDecodeRGBAInto( buffer.b, (size_t)length, webp_rgba, numPixels, w * 4 ) ) {
		ri.Free( webp_rgba );
		ri.FS_FreeFile( buffer.v );
		return;
	}

	if ( width )
		*width = w;
	if ( height )
		*height = h;

	*pic = webp_rgba;

	ri.FS_FreeFile( buffer.v );
}

