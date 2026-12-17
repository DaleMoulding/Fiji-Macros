// Macro to allow a user to chose individual cells with an ROI tool, then automatically measure the 
// distribution of the GFP channel signal in the Cell Membrane, ER and cytoplasm.
// user can save images from each analysis. 

// Input files are a single z slice from Nikon CRESTv3 spinning disk, pre-processed with NIS Denoise AI. 

// Results are compiled in the results table and will need to be processed in other software.
/*
 * Macro written by Dale Moulding October 2026
 * Please acknowledge its use!
 * Copyright (c) 2026 Dale Moulding, UCL. Made available for use under the MIT license.
 * https://opensource.org/licenses/MIT
 * 
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in all
 * copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
 * SOFTWARE.
 */


//v002 just added annotions & MIT license

// remove unsharp mask for decon images
// use unsharp for denoised
// make memb threshold more generous Triangle


//draw around a cell
waitForUser("Draw a rectangle around the cell");

// get orig image name:
id=getImageID();
Fullname = getTitle();
Shortname = substring(Fullname, 0, lengthOf(Fullname)-4);

//Isolate the membrane signal in Ch1
run("Duplicate...", "title=Ch1Memb duplicate channels=1");
run("Subtract Background...", "rolling=50");
run("Unsharp Mask...", "radius=4 mask=0.80");
setAutoThreshold("Huang dark"); // Huang for denoised, Triangle for decon
setOption("BlackBackground", true);
run("Convert to Mask");

//select orig image & isolate the ER signal in Ch4
selectImage(id);
run("Duplicate...", "title=Ch4ER duplicate channels=4");
selectImage("Ch4ER");
run("Subtract Background...", "rolling=50");
run("Unsharp Mask...", "radius=4 mask=0.80");
setAutoThreshold("Li dark");
setOption("BlackBackground", true);
run("Convert to Mask");
run("Divide...", "value=255.000");
setMinAndMax(0, 1);

// select orig image & isolate the GFP signal in Ch3
selectImage(id);
run("Duplicate...", "title=Ch3GFP duplicate channels=3");
run("Subtract Background...", "rolling=50");
run("Unsharp Mask...", "radius=4 mask=0.80");
selectImage("Ch1Memb");
run("Divide...", "value=255");
setMinAndMax(0, 1);
imageCalculator("Multiply create", "Ch3GFP","Ch1Memb");
rename(Shortname+" Ch3 in Memb");


//remove Memb overlap from ER mask
imageCalculator("Subtract create", "Ch4ER","Ch1Memb");

imageCalculator("Multiply create", "Ch3GFP","Result of Ch4ER");
rename(Shortname+" Ch3GFP in ER");


// make a 3rd image of the rest of the GFP signal
imageCalculator("OR create", "Ch1Memb","Ch4ER");
selectImage("Result of Ch1Memb");
run("Multiply...", "value=255.000");
run("Invert");
run("Divide...", "value=255.000");
rename("NonER NonMemb");
imageCalculator("Multiply create", "Ch3GFP","NonER NonMemb");
rename(Shortname+" Ch3GFP NonER NonMemb");


// measure all 3

run("Set Measurements...", "mean standard integrated display redirect=None decimal=0");

selectImage(Shortname+" Ch3 in Memb");
run("Measure");
selectImage(Shortname+" Ch3GFP in ER");
run("Measure");
selectImage(Shortname+" Ch3GFP NonER NonMemb");
run("Measure");

run("Merge Channels...", "c1=Ch1Memb c2=Ch4ER c3=[Result of Ch4ER] c4=[NonER NonMemb] create");
run("In [+]");
run("In [+]");
rename(Shortname+"-Masks");

run("Merge Channels...", "c1=["+Shortname+" Ch3 in Memb] c2=["+Shortname+" Ch3GFP in ER] c3=["+Shortname+" Ch3GFP NonER NonMemb] create");
rename(Shortname+"-GFP location");
run("In [+]");
run("In [+]");

Stack.setChannel(1);
run("Magenta");
Stack.setChannel(2);
run("Cyan");
Stack.setChannel(3);
run("Yellow");


waitForUser("Save any images \nor check results \nthen press ok to do another cell");
selectImage(id);
close("\\Others");

