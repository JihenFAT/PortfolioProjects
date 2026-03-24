/*
Cleaning Data using SQL queries
*/
--------------------------------------
SELECT * 
FROM `data-importation-468115.Data_Cleaning_Project.Nashville_housing_data` 

;
-------------------------------------------------------------------------------
-- Standardize Data Format

SELECT SaleDate, PARSE_DATE("%B %d, %Y",SaleDate) AS ConvertedSaleDate--PARSE_DATE will parse the provided string into a DATE type value format (YYYY-MM-DD)
FROM `data-importation-468115.Data_Cleaning_Project.Nashville_housing_data` 
LIMIT 100
;
/*
UPDATE `data-importation-468115.Data_Cleaning_Project.Nashville_housing_data`
SET SaleDate = PARSE_DATE("%B %d, %Y",SaleDate)
*/
-- since BQ sandbox doesn't accept update table i'll proceed differently 
-- Save the data in a new table then work with the new table!
SELECT * EXCEPT (SaleDate), PARSE_DATE("%B %d, %Y",SaleDate) AS ConvertedSaleDate
FROM `data-importation-468115.Data_Cleaning_Project.Nashville_housing_data` 
;

---------------------------------------------------------------------------------------------------
-- Populate Property Address data

SELECT PropertyAddress
FROM `data-importation-468115.Data_Cleaning_Project.Nashville_Housing_V1` 
WHERE PropertyAddress IS NULL
;

SELECT a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, IFNULL(a.PropertyAddress, b.PropertyAddress)
FROM `data-importation-468115.Data_Cleaning_Project.Nashville_Housing_V1` AS a
JOIN `data-importation-468115.Data_Cleaning_Project.Nashville_Housing_V1` AS b
ON  a.ParcelID = b.ParcelID
AND a.UniqueID_ <> b.UniqueID_
WHERE a.PropertyAddress IS NULL
;
---------------------------------------------------------------------------------------------------
-- Breaking out Address into Individual Columns (Address, City, State)

SELECT PropertyAddress,
SUBSTR(PropertyAddress ,1, STRPOS(PropertyAddress, ',') - 1) AS Address,
SUBSTR(PropertyAddress ,STRPOS(PropertyAddress, ',') + 1, LENGTH(PropertyAddress)) AS City
      
FROM `data-importation-468115.Data_Cleaning_Project.Nashville_Housing_V1` ;

-- Updating table's columns

ALTER TABLE `data-importation-468115.Data_Cleaning_Project.Nashville_housing_data`
ADD PropertySplitAddress Nvarchar(255);

UPDATE `data-importation-468115.Data_Cleaning_Project.Nashville_housing_data`
SET PropertySplitAddress = SUBSTR(PropertyAddress ,1, STRPOS(PropertyAddress, ',') - 1);

ALTER TABLE `data-importation-468115.Data_Cleaning_Project.Nashville_housing_data`
ADD PropertySplitCity Nvarchar(255);

UPDATE `data-importation-468115.Data_Cleaning_Project.Nashville_housing_data`
SET PropertySplitCity = SUBSTR(PropertyAddress ,STRPOS(PropertyAddress, ',') + 1, LENGTH(PropertyAddress));


-- Breaking out the owner address using another funstion to split the string

SELECT OwnerAddress
FROM `data-importation-468115.Data_Cleaning_Project.Nashville_Housing_V1` ;

----------------------------------------------------------------------------------------------
-- Change 'Y' and 'N' to 'Yes' and 'No' in "Sold as Vacant" field

SELECT DISTINCT(SoldAsVacant), COUNT(SoldAsVacant)
FROM `data-importation-468115.Data_Cleaning_Project.Nashville_Housing_V1` 
GROUP BY SoldAsVacant
ORDER BY 2;

SELECT SoldAsVacant, 
  CASE WHEN SoldAsVacant = 'Y' THEN 'Yes'
       WHEN SoldAsVacant = 'N' THEN 'No'
       ELSE SoldAsVacant
       END
FROM `data-importation-468115.Data_Cleaning_Project.Nashville_Housing_V1` ;

----------------------------------------------------------------------------------------
-- Remove Duplicates
WITH RowNumCTE AS (
SELECT *,
  ROW_NUMBER() OVER (
  PARTITION BY ParcelID,
                PropertyAddress,
                SalePrice,
                ConvertedSaleDate,
                LegalReference
                ORDER BY
                  UniqueID_
  )row_num

FROM `data-importation-468115.Data_Cleaning_Project.Nashville_Housing_V1` 
)

-- --Look for the duplicates in the table
SELECT *
FROM RowNumCTE
WHERE row_num > 1
ORDER BY PropertyAddress;
-- --Delete duplicates

DELETE
FROM RowNumCTE
WHERE row_num > 1 

--------------------------------------------------------------------------------
-- Delete Unused Columns

ALTER TABLE `data-importation-468115.Data_Cleaning_Project.Nashville_Housing_V1` 
DROP COLUMN OwnerAddress, TaxDistrict, PropertyAddress, SaleDate
