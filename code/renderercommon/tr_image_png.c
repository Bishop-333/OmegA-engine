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

#define SPNG_STATIC
#include "../thirdparty/libjpeg-turbo/src/spng/spng.h"

void R_LoadPNG( const char *name, byte **pic, int *width, int *height )
{
	size_t numPixels;
	union {
		byte *b;
		void *v;
	} buffer;
	spng_ctx *ctx;
	struct spng_ihdr ihdr;
	byte *png_rgba;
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

	ctx = spng_ctx_new( 0 );
	if ( !ctx ) {
		ri.FS_FreeFile( buffer.v );
		return;
	}

	spng_set_png_buffer( ctx, buffer.b, (size_t)length );

	if ( spng_get_ihdr( ctx, &ihdr ) != SPNG_OK || spng_decoded_image_size( ctx, SPNG_FMT_RGBA8, &numPixels ) != SPNG_OK ) {
		spng_ctx_free( ctx );
		ri.FS_FreeFile( buffer.v );
		return;
	}

	png_rgba = ri.Malloc( numPixels );

	if ( spng_decode_image( ctx, png_rgba, numPixels, SPNG_FMT_RGBA8, SPNG_DECODE_TRNS ) != SPNG_OK ) {
		ri.Free( png_rgba );
		spng_ctx_free( ctx );
		ri.FS_FreeFile( buffer.v );
		return;
	}

	if ( width )
		*width = (int)ihdr.width;
	if ( height )
		*height = (int)ihdr.height;

	*pic = png_rgba;

	spng_ctx_free( ctx );
	ri.FS_FreeFile( buffer.v );
}
