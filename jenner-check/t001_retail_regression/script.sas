/* Sample data standing in for Project 04_Retail Analysis_Dataset.xlsx (same columns used by the analysis) */
DATA WORK.RETAIL;
  INPUT Sales Quantity Profit Discount Shipping_Cost;
  DATALINES;
118.03 6 283.32 0 42.5
29.79 9 10.12 0.1 13.29
64.79 7 113.82 0.3 19.23
208.83 2 283.18 0 46.96
70.89 7 -4.13 0.1 4.7
84.46 3 153.02 0.1 30.21
151.34 4 99.17 0 23.31
145.46 4 138.85 0.2 27.76
174.53 8 95.71 0.1 17.21
179.38 4 6.19 0.3 7.45
133.79 8 72.14 0 28.28
162.59 3 222.29 0.3 30.56
148.62 2 224.66 0.2 38.85
83.44 6 170.2 0.3 32.44
115.61 2 282.3 0 43.88
127.35 5 187.08 0.3 42.32
163.14 7 263.85 0.3 39.26
84.68 2 137.98 0.2 21.7
66.7 4 107.33 0.3 31.3
200.03 8 108.53 0.1 19.3
163.62 9 69.09 0.2 17.18
133.17 7 286.47 0.1 38.24
62.45 4 -16.14 0.1 14.85
199.54 1 26.62 0.2 14.35
187.42 9 284.07 0 47.53
138.34 9 105.56 0 21.25
99.29 7 -0.08 0.1 2.27
148.67 2 88.82 0 12.66
36.4 9 12.47 0 9.4
244.93 4 176.5 0.2 25.0
;
RUN;

PROC CONTENTS DATA=WORK.RETAIL; 
RUN;

/* A NEW VARIABLE NAMED TOTAL_SALES HAS TO BE CREATED. 
AS THE GIVEN DATASET HAS NO PROVISION TO MEASURE THE TOTAL SALE OF EACH PRODUCT. 
       Total_Sales = Sales*Quantity is being created*/
      
proc sql;
create table RETAIL_CHANGED as
	select *, Sales*Quantity as Total_Sales from RETAIL;
	quit;
	

/* TO GET DESCRIPTIVE STATISTICS */
Proc Means data=RETAIL_CHANGED;
run;


/* CHECHKING SIGNIFICANCE OF INDIVIDUAL VARIABLE WITH TOTAL_SALES*/
proc reg data=RETAIL_CHANGED;
	model Total_Sales = Quantity; /*Checking the suitability of variable quatity*/
	var Total_Sales;
	Run;

/*It can be seen that hypothesis testing shows positive correlation with 42% predictability. 
Implies Quantity is a significant variable.*/

/*Checking the suitability of variable PROFIT.*/
proc reg data=RETAIL_CHANGED;
	model Total_Sales = Profit; /*Checking the suitability of variable Profit*/
	var Total_Sales;
	Run;
/* hypothesis testing shows positive correlation with 30% predictability.
 Pr value (<0.05) satisfied to negate the null hypothesis. 
Implies Profit is a significant variable with linear relation with Total_Sales.
Also notice Coefficient of Variance which is higher at 45%*/

/*Checking the suitability of variable DISCOUNT.*/
proc reg data=RETAIL_CHANGED;
	model Total_Sales = Discount; 
	var Total_Sales;
	Run;
/*The t-test data shows that there is no significant correlation with this variable to 
the value of Dependant variable. 
The p-value of 0.84 is way above 0.05.
R-Square data shows no predictability too with a poor value of .0014%. 
Hence Discount is not a suitable variable for regression analysis.*/	

/*CHECKING Multivariate Regression Analysis*/
proc reg data=RETAIL_CHANGED;
	model Total_Sales = Quantity Profit Shipping_Cost;
	var Total_Sales;
	Run;
/*The assumption for performing regression analysis SHOWS THAT VARIABLES are not independent of each other. 
Shipping cost and Profit have a direct discernible relation here hence any one would suffice in predicting the variability with Total_Sales. 
Rest variables have good positive correlation with R^2 value boosted to over 88%*/

/* Performing Regression WITHOUT Shipping_Cost*/
proc reg data=RETAIL_CHANGED;
	model Total_Sales = Quantity Profit;
	var Total_Sales;
	Run;

/*1.  The R^2 88% IS VERY GOOD.
2. MEANS approximately 88% of the variation of Total_Sales is explained by the independent variables.
3. Based on t-test , the Pr-values for Quantity and Profit < 0.05 
indicating sufficient evidence for predicting the Total_Sales. 
4. This shows that increase in 1 quantity of product would raise the total sales by around $166 
and increase in profit by $1 would have meant sales would go up by $4.1.*/


/*The histogram and quantile plots show a healthy model.  
Performing BoxCox test to validate our model*/

ODS GRAPHICS ON;
 PROC TRANSREG DATA = RETAIL_CHANGED TEST;
 MODEL BOXCOX(Total_Sales) = IDENTITY(Quantity Profit: );
 RUN;
ODS GRAPHICS OFF;
