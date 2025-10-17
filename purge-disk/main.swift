/*******************************************************************************
 * The MIT License (MIT)
 *
 * Copyright (c) 2025, Jean-David Gadina - www.xs-labs.com
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the Software), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED AS IS, WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
 * THE SOFTWARE.
 ******************************************************************************/

import Foundation

do
{
    let desktop = try FileManager.default.desktopURL()
    let file    = desktop.appendingPathComponent( "purge-disk.tmp" )

    if FileManager.default.fileExists( atPath: file.path( percentEncoded: false ) )
    {
        try FileManager.default.removeItem( at: file )
    }

    guard FileManager.default.createFile( atPath: file.path( percentEncoded: false ), contents: nil, attributes: nil )
    else
    {
        throw RuntimeError( message: "Unable to create temporary file" )
    }

    let handle = try FileHandle( forWritingTo: file )
    let data   = Data( count: 1024 * 1024 * 1024 * 1 )
    let keep   = Int64( 1024 * 1024 * 1024 * 5 )

    print( "Reclaiming purgeable space:" )

    while true
    {
        let available = try FileManager.default.availableDiskSpace( at: desktop )

        if available <= keep
        {
            break
        }

        let fill   = available - keep
        let writes = stride( from: 0, to: fill, by: data.count ).reduce( 0 )
        {
            result, _ in result + 1
        }

        print( "    - Available: \( String.fromBytes( available ) ), filling \( String.fromBytes( writes * data.count ) )..." )

        try ( 0 ..< writes ).forEach
        {
            _ in

            try handle.seekToEnd()
            handle.write( data )
        }
    }

    try FileManager.default.removeItem( at: file )

    handle.closeFile()
    exit( EXIT_SUCCESS )
}
catch
{
    print( "Error: \( error.localizedDescription )" )
    exit( EXIT_FAILURE )
}
