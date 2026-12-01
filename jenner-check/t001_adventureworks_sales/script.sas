/*********************************************************************************/
/*NCC BAN130 Project: Group 8
Project Name: Adventure Works Product Sales Analysis
Team Members: Aaron, Goushalya,Parin, Sambhav, Sidek
Date: July 20, 2021*/
/*********************************************************************************/

/****************************  STEP 1 - Data Import ******************************/

libname AdvWorks '.';

/*Creating Product dataset from the available data file*/

/* Mock stand-in for AdventureWorks.xlsx, sheet Product (all columns character, as read from xlsx) */
Data AdvWorks.Product;
	infile datalines dlm='|' dsd truncover;
	length ProductID $4 Name $40 ProductNumber $12 Color $8 ListPrice $12 Size $4;
	input ProductID Name ProductNumber Color ListPrice Size;
	datalines;
707|Sport-100 Helmet, Red|HL-U509-R|Red|$34.99|
708|Sport-100 Helmet, Black|HL-U509|Black|$34.99|
709|Mountain Bike Socks, M|SO-B909-M|White|$9.50|M
710|Mountain Bike Socks, L|SO-B909-L|White|$9.50|L
711|Sport-100 Helmet, Blue|HL-U509-B|Blue|$34.99|
712|AWC Logo Cap|CA-1098|Multi|$8.99|
714|Long-Sleeve Logo Jersey, M|LJ-0192-M|Multi|$49.99|M
771|Mountain-100 Silver, 38|BK-M82S-38|Silver|$3399.99|38
780|Touring-1000 Yellow, 46|BK-T79Y-46|Yellow|$2384.07|46
836|ML Road Frame, 44|FR-R72R-44||$594.83|44
;
Run;

Title "Listing of Product";
Proc Print Data=AdvWorks.Product(obs=5);
Run;

Title "Contents and Description for Product";
Proc Contents Data = AdvWorks.Product;
Run;

/*Creating SalesOrderDetail dataset from the available data file*/

/* Mock stand-in for AdventureWorks.xlsx, sheet SalesOrderDetail (all columns character, as read from xlsx) */
Data AdvWorks.SalesOrderDetail;
	infile datalines dlm='|' dsd truncover;
	length SalesOrderID $6 SalesOrderDetailID $6 OrderQty $4 ProductID $4 UnitPrice $14 LineTotal $14 ModifiedDate $10;
	input SalesOrderID SalesOrderDetailID OrderQty ProductID UnitPrice LineTotal ModifiedDate;
	datalines;
43659|1|2|707|$34.99|$69.98|2013-05-30
43660|2|5|708|$34.99|$174.95|2013-06-01
43661|3|3|709|$9.50|$28.50|2013-07-14
43662|4|1|712|$8.99|$8.99|2013-08-02
43663|5|4|714|$49.99|$199.96|2014-01-20
43664|6|1|771|$3399.99|$3,399.99|2014-02-11
43665|7|2|780|$2384.07|$4,768.14|2014-03-05
43666|8|6|707|$34.99|$209.94|2014-04-18
43667|9|2|711|$34.99|$69.98|2012-12-31
43668|10|3|836|$594.83|$1,784.49|2014-06-09
43669|11|7|712|$8.99|$62.93|2014-07-22
43670|12|2|714|$49.99|$99.98|2013-11-03
;
Run;

Title "Listing of SalesOrderDetail";
Proc Print Data=AdvWorks.SalesOrderDetail(obs=5);
Run;

Title "Contents and Description for SalesOrderDetail";
Proc Contents Data =AdvWorks.SalesOrderDetail;
Run;

/****************************  STEP 2 - Data Cleaning ******************************/

/****************************    2.1 Product_Clean    ******************************/

/*Creating Product_Clean dataset with selected variables from Product dataset*/

Data AdvWorks.Product_Clean; 
	Set AdvWorks.Product (Keep=ProductID Name ProductNumber Color ListPrice);
Run;

Title "Listing of Product_Clean";
Proc Print Data=AdvWorks.Product_Clean(obs=5);
Run;

Title "Contents and Description for Product";
Proc Contents Data = AdvWorks.Product_Clean varnum;
Run;

/*Replacing Missing Values in Color variable by 'NA' */

Data AdvWorks.Product_Clean; 
	Set AdvWorks.Product_Clean;
	If missing(color) then Color='NA';
Run;

/* Checking frequency of Color variable after missing values are replaced with 'NA' */
Proc Freq Data = AdvWorks.Product_Clean;
	Table Color;
Run;

/* Inference : 248 missing values in Color variable are replaced by 'NA' */

/* Converting ListPrice variable to numeric datatype and formatting */

Data AdvWorks.Product_Clean; 
	Set AdvWorks.Product_Clean;
	ListPrice_num=input(ListPrice,dollar20.2);
	format ListPrice_num dollar20.2;
	drop ListPrice;
rename ListPrice_num=ListPrice;
Run;

Title "Listing of Product_Clean";
Proc Print Data=AdvWorks.Product_Clean(obs=5);
Run; 


/****************************    2.2 SalesOrderDetail_Clean    ******************************/

/*Creating SalesOrderDetail_Clean dataset with selected variables from SalesOrderDetail dataset*/

Data AdvWorks.SalesOrderDetail_Clean; 
	Set AdvWorks.SalesOrderDetail (Keep=SalesOrderID SalesOrderDetailID OrderQty ProductID UnitPrice LineTotal ModifiedDate);
Run;

Title "Listing of SalesOrderDetail_Clean";
Proc Print Data=AdvWorks.SalesOrderDetail_Clean(obs=5);
Run;

Title "Contents and Description for SalesOrderDetail";
Proc Contents Data = AdvWorks.SalesOrderDetail_Clean varnum;
Run;
	
Data AdvWorks.SalesOrderDetail_Clean; 
	Set AdvWorks.SalesOrderDetail_Clean;
	ModifiedDate_num=input(ModifiedDate,yymmdd10.);
	UnitPrice_num=input(UnitPrice,dollar20.2);
	LineTotal_num=input(LineTotal,dollar20.2);
	OrderQty_num=input(OrderQty,3.);
	format UnitPrice_num LineTotal_num dollar20.2;
	format ModifiedDate_num mmddyy10.;
	drop ModifiedDate UnitPrice LineTotal OrderQty;
	rename ModifiedDate_num=ModifiedDate UnitPrice_num=UnitPrice LineTotal_num=LineTotal OrderQty_num=OrderQty;
Run;

Title "Listing of SalesOrderDetail_Clean";
Proc Print Data=AdvWorks.SalesOrderDetail_Clean(obs=5);
Run;
	
Title "Contents and Description for SalesOrderDetail";
Proc Contents Data = AdvWorks.SalesOrderDetail_Clean varnum;
Run;

/* Including date for year 2013 and 2014 in ModifiedDate */
Data AdvWorks.SalesOrderDetail_Clean; 
	Set AdvWorks.SalesOrderDetail_Clean (where=(year(ModifiedDate) in (2013,2014)));
Run;

Title "Listing of SalesOrderDetail_Clean";
Proc Print Data=AdvWorks.SalesOrderDetail_Clean(obs=5);
Run;

/**************************** STEP 3 - 	Joining and Merging ****************************/

/*****************************    3.1 Creating SalesDetails Dataset  *******************/

/*Sorting SalesOrderDetail_Clean by ProductID*/
Proc Sort Data = AdvWorks.SalesOrderDetail_Clean;
    by ProductID;
Run;

/*Sorting Product_Clean by ProductID*/ 
Proc Sort Data = AdvWorks.Product_Clean;
    by ProductID;
Run;

/*Create a SalesDetails dataset by joining SalesOrderDetail_Clean and Product_Clean datasets by ProductID*/
Data AdvWorks.SalesDetails;
    merge  AdvWorks.SalesOrderDetail_Clean(in=DS1) AdvWorks.Product_Clean;
    by ProductID;
    if DS1;
    Drop SalesOrderID SalesOrderDetailID ProductNumber ListPrice;
Run;

Title "Listing of SalesDetails";
Proc print data=AdvWorks.SalesDetails(obs=5);
run;


/**************************   3.2 Creating a SalesAnalysis Dataset  *********************/

Title "Creating SalesAnalysis Dataset with SubTotal SubOrderQty";
Proc Summary Data=AdvWorks.SalesDetails;
by ProductId;
    ID ModifiedDate UnitPrice LineTotal OrderQty Name Color;
    Var LineTotal OrderQty  ;
    Output out=AdvWorks.SalesAnalysis(Drop=_type_ _freq_) Sum=SubTotal SubOrderQty;
Run;

/* Formatting SubTotal Variable */
Data AdvWorks.SalesAnalysis;
	Set AdvWorks.SalesAnalysis;
	Format SubTotal dollar11.2;
Run;

Title "Listing of SalesAnalysis";
Proc Print Data=AdvWorks.SalesAnalysis(Obs=5);
run;

/* Alternate Approach 
Data AdvWorks.SalesAnalysis;
	Set Advworks.SalesDetails;
	by ProductId;
	if first.ProductId then SubTotal=0 ;
		Subtotal+ LineTotal ;
		if first.ProductId then SubOrderQty=0;
			SubOrderQty+ OrderQty;
		if last.ProductId;
	if last.ProductId;
format subtotal dollar11.2;
run;
*/

/**************************** STEP 4 - 	Data Analysis  ****************************/


proc sort data=advworks.salesanalysis out=sales_color;
	by color;
run;

/* 1.	How many Red color Helmets are sold in 2013 and 2014? */
Title 'Total sale of Red color Helmet';

proc print data=sales_color;
	sum suborderqty;
	where name='Sport-100 Helmet, Red';
run;

/* A. 4657 */


/* 	How many items sold in 2013 and 2014 have a Multi color? */

title 'Total number of sale of Multi color products ';

proc print data=sales_color;
	sum suborderqty;
	where color='Multi';
run;

/* A.  15009 */


/*  What is the combined Sales total for all the helmets sold in 2013 and 2014? */


title 'Total sales revenue of Helmet';
proc print data=sales_color;
	where find(name, "Helmet", "i");
	sum subtotal;
run;

/* A. $381,800.34 */


/* 	How many Yellow Color Touring-1000 where sold in 2013 and 2014? */
proc print data=sales_color;
	sum suborderqty;
	where name contains ('Touring-1000 Yellow');
run;

/* A. 3168 */

/*	What was the total sales in 2013 and 2014? */

Title 'Total sales in the year 2013 and 2014';
proc print data=sales_color;
	sum subtotal;
	format subtotal dollar11.2;
run;

/*  $63680407.86  */

/* Barchart  */

proc sgplot data = advworks.salesanalysis;
vbar color;
title 'Sales by Color';
run;

/******************************************************************************/





















