# Documentation copied from FatSecret API docs

## Authentication

Note that you must be signed up as a developer, and agree to our Terms of Service in order to obtain the credentials required to send requests to the REST API.


For OAuth 2.0: Client ID and Client Secret
For OAuth 1.0 Consumer Key and Shared Secret
There are two types of request that the REST API Supports:


Signed Requests
Signed and Delegated Requests

While OAuth 1.0 supports both types of requests, OAuth 2.0 only support the Signed Requests!
Signed Requests (Client ID and Token - OAuth 2.0, Consumer Key and Signature - OAuth 1.0)
All requests to the REST API must be signed (using your Shared Secret).

Signed Requests, unlike Signed and Delegated Requests, don't represent information for a specific user's profile on the fatsecret Platform. For example, the food.get.v5 API method provides nutritional details for a chosen food. Since the response gives information about a shared concept (such as a single food item) without tailoring to any specific user, you must sign requests to the food.get.v5 API method. This signature verifies the request, eliminating the need for additional user-specific credentials.

We provide a REST-like API that allows developers to integrate fatsecret Platform features into their applications. To get started:

Register for an account.
Generate an application Consumer Key and associated Consumer Secret.
URL based integration
All Requests to the fatsecret Platform REST API using URL path and method based integrations should be made to server "https://platform.fatsecret.com/rest/".

For example, a correctly authenticated request to the food.get.v4 API method would appear as follows:

OAuth2.0
OAuth1.0

GET https://platform.fatsecret.com/rest/food/v5?
food_id=33691&
Content-Type: application/json
Header: Authorization: Bearer {Access Token}
food_id=33691&format=json
                
Method based integration
All Requests to the fatsecret Platform REST API using "method" parameters should be directed to "https://platform.fatsecret.com/rest/server.api".

Requests must include a method parameter, distinguishing the different types of calls available. For example, a correctly authenticated request to the food.get.v5 API method would appear as follows:

OAuth2.0
OAuth1.0

POST https://platform.fatsecret.com/rest/server.api
Content-Type: application/json
Header: Authorization: Bearer {Access Token}
Parameters: method=food.get.v5&food_id=33691&format=json
                
Please take some time to read our authentication guide. OAuth 2.0 and OAuth 1.0 are supported.

## Search API

Foods: Search
v4 
OAuth 2.0 OAuth 1.0 Latest Premier Exclusive
Description
Conducts a search of the food database using the search expression specified. The results are paginated according to a zero-based "page" offset. Successive pages of results may be retrieved by specifying a starting page offset value. For instance, specifying a max_results of 10 and page_number of 4 will return results numbered 41-50.

Returns detailed nutritional information for the specified food. Use this call to display nutrition values for a food to users.

An interactive demonstration of our Food Search API can be accessed here

Why are we introducing version 4?
We are introducing version 4 to correspond to an update for the food.get.v5 which includes additional standardized servings for foods where food_type is Brand, and where the existing serving includes a serving amount.

The additional servings will be either 100 g, 100 ml or 1 oz and 100 g, depending on the existing serving measurement unit, and will always have a serving_id=0

Note: These new derived servings cannot be used to add to a food entry via food_entry.create.

Parameters
URL / Method
NAME	TYPE	REQUIRED	DESCRIPTION
URL (new)
Method	N/A	Required	"https://platform.fatsecret.com/rest/foods/search/v4"
HTTP "GET"
OR
method	String	Required	"foods.search.v4" (included with other parameters)
Additional Parameters
NAME	TYPE	REQUIRED	DESCRIPTION
search_expression	String	Optional	Search expression to match on food names
page_number	Int	Optional	Zero-based offset into the results for the query
max_results	Int	Optional	Maximum number of results to return (default value is 20). This number cannot be greater than 50
include_sub_categories	Boolean	Optional	Response will include the names of all sub categories associated with the food
include_food_images	Boolean	Optional	Response will include food image in the response. (Requires separate premier offering, please contact us in order for this feature to be enabled for your account)
include_food_attributes	Boolean	Optional	Response will include food dietary preferences and allergens if available. (Requires separate premier offering, please contact us in order for this feature to be enabled for your account)
flag_default_serving	Boolean	Optional	Either "true" or "false" - the response will flag one of the servings as the default serving (the suggested or most commonly chosen option)
region	String	Optional	Results will be filtered by region. E.G.: "FR" returns results from France. If not specified this will default to "US" (United States). Click here for full documentation on localization.
language	String	Optional	(Ignored unless region is also specified) Results will be in the specified language. E.G.: "fr" returns results in French
format	String	Optional	The desired response format. Valid response formats are "xml" or "json" (default value is "xml").
Scopes for OAuth2 integration: premier
Response
The only storable values returned by this call are food_id and serving_id.
Each foods_search element contains information as follows:

NAME	TYPE	DESCRIPTION
max_results	Int	Maximum number of results to return (default value is 20). This number cannot be greater than 50
total_results	Int	Total number of search results matching the search expression
page_number	Int	Zero-based offset into the results for the query
Each food element contains information as follows:

NAME	TYPE	DESCRIPTION
food_id	Long	Unique food identifier
food_name	String	Name of the food, not including the brand name. E.G.: "Instant Oatmeal"
food_type	String	Takes the value "Brand" or "Generic". Indicates whether the food is a brand or generic item
food_url	String	URL of this food item on foods.fatsecret.com
brand_name	String	Brand name, only when food_type is "Brand". E.G.: "Quaker"
Each food_sub_categories element contains information as follows:

NAME	TYPE	DESCRIPTION
food_sub_category	String	(Premier Exclusive) Sub category of the food
Each food_image element contains information as follows:

NAME	TYPE	DESCRIPTION
image_url	String	Image url for a food image
image_type	String	A type identifier for the image (Standard / Isolated)
Each allergen element contains information as follows:

NAME	TYPE	DESCRIPTION
id	Long	Unique allergen identifier
name	Long	Allergen name (English only). Values include Egg, Fish, Gluten, Lactose, Milk, Nuts, Peanuts, Sesame, Shellfish, Soy
value	Ternary	Allergen value. Valid values are 1 (True), 0 (False) and -1 (Unknown). Eg. Soy: 1 (Contains soy), 0 (Does not contain soy), -1 (Unknown)
Each preference element contains information as follows:

NAME	TYPE	DESCRIPTION
id	Long	Unique preference identifier
name	Long	Preference name (English only). Values include Vegan, Vegetarian
value	Ternary	Preference value. Valid values are 1 (True), 0 (False) and -1 (Unknown). Eg. Vegan: 1 (Is vegan), 0 (Is not vegan), -1 (Unknown)
Each serving element contains information as follows:

NAME	TYPE	DESCRIPTION
serving_id	Long	Unique serving identifier
serving_description	String	Full description of the serving size. E.G.: "1 cup" or "100 g"
serving_url	String	URL of the serving size for this food item on foods.fatsecret.com
metric_serving_amount	Decimal	Metric quantity combined with metric_serving_unit to derive the total standardized quantity of the serving (where available)
metric_serving_unit	String	Metric unit of measure for the serving size – either "g" or "ml" or "oz" – combined with metric_serving_amount to derive the total standardized quantity of the serving (where available)
number_of_units	Decimal	Number of units in this standard serving size. For instance, if the serving description is "2 tablespoons" the number of units is "2", while if the serving size is "1 cup" the number of units is "1". Please note that this is only applicable for when food_type is "Generic" whereas for "Brand" the number of units will always be "1"
measurement_description	String	A description of the unit of measure used in the serving description. For instance, if the description is "1/2 cup" the measurement description is "cup", while if the serving size is "100 g" the measurement description is "g". Please note that this is only applicable for when food_type is "Generic" whereas for "Brand" the measurement description will always be "serving"
calories	Decimal	Energy content in kcal
carbohydrate	Decimal	Total carbohydrate content in grams
protein	Decimal	Protein content in grams
fat	Decimal	Total fat content in grams
saturated_fat	Decimal	Saturated fat content in grams (where available)
polyunsaturated_fat	Decimal	Polyunsaturated fat content in grams (where available)
monounsaturated_fat	Decimal	Monounsaturated fat content in grams (where available)
cholesterol	Decimal	Cholesterol content in milligrams (where available)
sodium	Decimal	Sodium content in milligrams (where available)
potassium	Decimal	Potassium content in milligrams (where available)
fiber	Decimal	Fiber content in grams (where available)
sugar	Decimal	Sugar content in grams (where available)
vitamin_a	Decimal	Vitamin A content in micrograms (where available)
vitamin_c	Decimal	Vitamin C content in milligrams (where available)
calcium	Decimal	Calcium content in milligrams (where available)
iron	Decimal	Iron content in milligrams (where available)
is_default	Int	(Premier Exclusive) Only included if its the suggested or most commonly chosen option. If included equals 1
trans_fat	Decimal	Trans fat content in grams (where available)
added_sugars	Decimal	Added Sugars content in grams (where available)
vitamin_d	Decimal	Vitamin D content in micrograms (where available)
Example Response
Xml
Json
Example 1:

{
  "foods_search": {
    "max_results": "1",
    "total_results": "1129",
    "page_number": "0",
    "results": {
      "food": [
        {
          "food_id": "1641",
          "food_name": "Chicken Breast",
          "food_type": "Generic",
          "food_sub_categories": {
            "food_sub_category": [
              "Chicken Breast",
              "Chicken"
            ]
          },
          "food_url": "https://foods.fatsecret.com/calories-nutrition/generic/chicken-breast-ns-as-to-skin-eaten",
          "food_images": {
            "food_image": [
              {
                "image_url": "https://www.foodimagedb.com/food-images/bc47e77b-3a5c-4a8e-aa6c-786646a8934a_1024x1024.png",
                "image_type": "1"
              },
              {
                "image_url": "https://www.foodimagedb.com/food-images/bc47e77b-3a5c-4a8e-aa6c-786646a8934a_400x400.png",
                "image_type": "1"
              },
              {
                "image_url": "https://www.foodimagedb.com/food-images/bc47e77b-3a5c-4a8e-aa6c-786646a8934a_72x72.png",
                "image_type": "1"
              }
            ]
          },
          "food_attributes": {
            "allergens": {
              "allergen": [
                {
                  "id": "850",
                  "name": "Milk",
                  "value": "0"
                },
                {
                  "id": "26216",
                  "name": "Lactose",
                  "value": "0"
                },
                {
                  "id": "51582",
                  "name": "Egg",
                  "value": "0"
                },
                {
                  "id": "76948",
                  "name": "Fish",
                  "value": "0"
                },
                {
                  "id": "102314",
                  "name": "Gluten",
                  "value": "0"
                },
                {
                  "id": "127680",
                  "name": "Nuts",
                  "value": "0"
                },
                {
                  "id": "153046",
                  "name": "Peanuts",
                  "value": "0"
                },
                {
                  "id": "178412",
                  "name": "Shellfish",
                  "value": "0"
                },
                {
                  "id": "203778",
                  "name": "Soy",
                  "value": "0"
                },
                {
                  "id": "279876",
                  "name": "Sesame",
                  "value": "0"
                }
              ]
            },
            "preferences": {
              "preference": [
                {
                  "id": "229144",
                  "name": "Vegetarian",
                  "value": "0"
                },
                {
                  "id": "254510",
                  "name": "Vegan",
                  "value": "0"
                }
              ]
            }
          },
          "servings": {
            "serving": [
              {
                "serving_id": "50321",
                "serving_description": "100 g",
                "serving_url": "https://foods.fatsecret.com/calories-nutrition/generic/chicken-breast-ns-as-to-skin-eaten?portionid=50321&portionamount=100.000",
                "metric_serving_amount": "100.000",
                "metric_serving_unit": "g",
                "number_of_units": "100.000",
                "measurement_description": "g",
                "calories": "195",
                "carbohydrate": "0",
                "protein": "29.55",
                "fat": "7.72",
                "saturated_fat": "2.172",
                "polyunsaturated_fat": "1.646",
                "monounsaturated_fat": "3.005",
                "cholesterol": "83",
                "sodium": "393",
                "potassium": "243",
                "fiber": "0",
                "sugar": "0",
                "vitamin_a": "28",
                "vitamin_c": "0",
                "calcium": "14",
                "iron": "1.06"
              },
              {
                "serving_id": "5034",
                "serving_description": "1/2 small (yield after cooking, bone removed)",
                "serving_url": "https://foods.fatsecret.com/calories-nutrition/generic/chicken-breast-ns-as-to-skin-eaten?portionid=5034&portionamount=0.500",
                "metric_serving_amount": "84.000",
                "metric_serving_unit": "g",
                "number_of_units": "0.500",
                "measurement_description": "small breast (yield after cooking, bone removed)",
                "calories": "164",
                "carbohydrate": "0",
                "protein": "24.82",
                "fat": "6.48",
                "saturated_fat": "1.824",
                "polyunsaturated_fat": "1.383",
                "monounsaturated_fat": "2.524",
                "cholesterol": "70",
                "sodium": "330",
                "potassium": "204",
                "fiber": "0",
                "sugar": "0",
                "vitamin_a": "24",
                "vitamin_c": "0",
                "calcium": "12",
                "iron": "0.89"
              },
              {
                "serving_id": "4833",
                "serving_description": "1 oz boneless, cooked",
                "serving_url": "https://foods.fatsecret.com/calories-nutrition/generic/chicken-breast-ns-as-to-skin-eaten?portionid=4833&portionamount=1.000",
                "metric_serving_amount": "28.350",
                "metric_serving_unit": "g",
                "number_of_units": "1.000",
                "measurement_description": "oz, boneless, cooked",
                "calories": "55",
                "carbohydrate": "0",
                "protein": "8.38",
                "fat": "2.19",
                "saturated_fat": "0.616",
                "polyunsaturated_fat": "0.467",
                "monounsaturated_fat": "0.852",
                "cholesterol": "24",
                "sodium": "111",
                "potassium": "69",
                "fiber": "0",
                "sugar": "0",
                "vitamin_a": "8",
                "vitamin_c": "0",
                "calcium": "4",
                "iron": "0.30"
              },
              {
                "serving_id": "5035",
                "serving_description": "1/2 medium (yield after cooking, bone removed)",
                "serving_url": "https://foods.fatsecret.com/calories-nutrition/generic/chicken-breast-ns-as-to-skin-eaten?portionid=5035&portionamount=0.500",
                "metric_serving_amount": "98.000",
                "metric_serving_unit": "g",
                "number_of_units": "0.500",
                "measurement_description": "medium breast (yield after cooking, bone removed)",
                "calories": "191",
                "carbohydrate": "0",
                "protein": "28.96",
                "fat": "7.57",
                "saturated_fat": "2.128",
                "polyunsaturated_fat": "1.613",
                "monounsaturated_fat": "2.945",
                "cholesterol": "81",
                "sodium": "385",
                "potassium": "238",
                "fiber": "0",
                "sugar": "0",
                "vitamin_a": "27",
                "vitamin_c": "0",
                "calcium": "14",
                "iron": "1.04"
              },
              {
                "serving_id": "5036",
                "serving_description": "1/2 large (yield after cooking, bone removed)",
                "serving_url": "https://foods.fatsecret.com/calories-nutrition/generic/chicken-breast-ns-as-to-skin-eaten?portionid=5036&portionamount=0.500",
                "metric_serving_amount": "111.000",
                "metric_serving_unit": "g",
                "number_of_units": "0.500",
                "measurement_description": "large breast (yield after cooking, bone removed)",
                "calories": "216",
                "carbohydrate": "0",
                "protein": "32.80",
                "fat": "8.57",
                "saturated_fat": "2.411",
                "polyunsaturated_fat": "1.827",
                "monounsaturated_fat": "3.335",
                "cholesterol": "92",
                "sodium": "436",
                "potassium": "270",
                "fiber": "0",
                "sugar": "0",
                "vitamin_a": "31",
                "vitamin_c": "0",
                "calcium": "16",
                "iron": "1.18"
              },
              {
                "serving_id": "5041",
                "serving_description": "1 oz boneless (yield after cooking)",
                "serving_url": "https://foods.fatsecret.com/calories-nutrition/generic/chicken-breast-ns-as-to-skin-eaten?portionid=5041&portionamount=1.000",
                "metric_serving_amount": "18.000",
                "metric_serving_unit": "g",
                "number_of_units": "1.000",
                "measurement_description": "oz, boneless, raw (yield after cooking)",
                "calories": "35",
                "carbohydrate": "0",
                "protein": "5.32",
                "fat": "1.39",
                "saturated_fat": "0.391",
                "polyunsaturated_fat": "0.296",
                "monounsaturated_fat": "0.541",
                "cholesterol": "15",
                "sodium": "71",
                "potassium": "44",
                "fiber": "0",
                "sugar": "0",
                "vitamin_a": "5",
                "vitamin_c": "0",
                "calcium": "3",
                "iron": "0.19"
              },
              {
                "serving_id": "5040",
                "serving_description": "1 oz raw (yield after cooking, bone removed)",
                "serving_url": "https://foods.fatsecret.com/calories-nutrition/generic/chicken-breast-ns-as-to-skin-eaten?portionid=5040&portionamount=1.000",
                "metric_serving_amount": "15.000",
                "metric_serving_unit": "g",
                "number_of_units": "1.000",
                "measurement_description": "oz, raw (yield after cooking, bone removed)",
                "calories": "29",
                "carbohydrate": "0",
                "protein": "4.43",
                "fat": "1.16",
                "saturated_fat": "0.326",
                "polyunsaturated_fat": "0.247",
                "monounsaturated_fat": "0.451",
                "cholesterol": "12",
                "sodium": "59",
                "potassium": "36",
                "fiber": "0",
                "sugar": "0",
                "vitamin_a": "4",
                "vitamin_c": "0",
                "calcium": "2",
                "iron": "0.16"
              },
              {
                "serving_id": "4834",
                "serving_description": "1 cup cooked, diced",
                "serving_url": "https://foods.fatsecret.com/calories-nutrition/generic/chicken-breast-ns-as-to-skin-eaten?portionid=4834&portionamount=1.000",
                "metric_serving_amount": "135.000",
                "metric_serving_unit": "g",
                "number_of_units": "1.000",
                "measurement_description": "cup, cooked, diced",
                "calories": "263",
                "carbohydrate": "0",
                "protein": "39.89",
                "fat": "10.42",
                "saturated_fat": "2.932",
                "polyunsaturated_fat": "2.222",
                "monounsaturated_fat": "4.056",
                "cholesterol": "112",
                "sodium": "531",
                "potassium": "328",
                "fiber": "0",
                "sugar": "0",
                "vitamin_a": "38",
                "vitamin_c": "0",
                "calcium": "19",
                "iron": "1.43"
              },
              {
                "serving_id": "5039",
                "serving_description": "1 oz, with bone cooked (yield after bone removed)",
                "serving_url": "https://foods.fatsecret.com/calories-nutrition/generic/chicken-breast-ns-as-to-skin-eaten?portionid=5039&portionamount=1.000",
                "metric_serving_amount": "24.000",
                "metric_serving_unit": "g",
                "number_of_units": "1.000",
                "measurement_description": "oz, with bone, cooked (yield after bone removed)",
                "calories": "47",
                "carbohydrate": "0",
                "protein": "7.09",
                "fat": "1.85",
                "saturated_fat": "0.521",
                "polyunsaturated_fat": "0.395",
                "monounsaturated_fat": "0.721",
                "cholesterol": "20",
                "sodium": "94",
                "potassium": "58",
                "fiber": "0",
                "sugar": "0",
                "vitamin_a": "7",
                "vitamin_c": "0",
                "calcium": "3",
                "iron": "0.25"
              },
              {
                "serving_id": "5043",
                "serving_description": "1 serving (98 g)",
                "serving_url": "https://foods.fatsecret.com/calories-nutrition/generic/chicken-breast-ns-as-to-skin-eaten?portionid=5043&portionamount=1.000",
                "metric_serving_amount": "98.000",
                "metric_serving_unit": "g",
                "number_of_units": "1.000",
                "measurement_description": "serving (98g)",
                "calories": "191",
                "carbohydrate": "0",
                "protein": "28.96",
                "fat": "7.57",
                "saturated_fat": "2.128",
                "polyunsaturated_fat": "1.613",
                "monounsaturated_fat": "2.945",
                "cholesterol": "81",
                "sodium": "385",
                "potassium": "238",
                "fiber": "0",
                "sugar": "0",
                "vitamin_a": "27",
                "vitamin_c": "0",
                "calcium": "14",
                "iron": "1.04"
              }
            ]
          }
        }
      ]
    }
  }
}
Example 2:

{
  "foods_search": {
    "max_results": "1",
    "total_results": "220",
    "page_number": "0",
    "results": {
      "food": [
        {
          "food_id": "50953",
          "food_name": "Whole Grain Cheerios",
          "brand_name": "General Mills",
          "food_type": "Brand",
          "food_sub_categories": {
            "food_sub_category": [
              "Cereal"
            ]
          },
          "food_url": "https://foods.fatsecret.com/calories-nutrition/general-mills/whole-grain-cheerios",
          "food_attributes": {
            "allergens": {
              "allergen": [
                {
                  "id": "24904",
                  "name": "Fish",
                  "value": "-1"
                },
                {
                  "id": "24905",
                  "name": "Soy",
                  "value": "-1"
                },
                {
                  "id": "24906",
                  "name": "Nuts",
                  "value": "-1"
                },
                {
                  "id": "24907",
                  "name": "Lactose",
                  "value": "-1"
                },
                {
                  "id": "24908",
                  "name": "Shellfish",
                  "value": "-1"
                },
                {
                  "id": "24909",
                  "name": "Egg",
                  "value": "-1"
                },
                {
                  "id": "24910",
                  "name": "Sesame",
                  "value": "-1"
                },
                {
                  "id": "24911",
                  "name": "Peanuts",
                  "value": "-1"
                },
                {
                  "id": "24912",
                  "name": "Gluten",
                  "value": "-1"
                },
                {
                  "id": "24913",
                  "name": "Milk",
                  "value": "-1"
                }
              ]
            },
            "preferences": {
              "preference": [
                {
                  "id": "24914",
                  "name": "Vegan",
                  "value": "-1"
                },
                {
                  "id": "24915",
                  "name": "Vegetarian",
                  "value": "-1"
                }
              ]
            }
          },
          "servings": {
            "serving": [
              {
                "serving_id": "100675",
                "serving_description": "1 cup",
                "serving_url": "https://foods.fatsecret.com/calories-nutrition/general-mills/whole-grain-cheerios",
                "metric_serving_amount": "30.000",
                "metric_serving_unit": "g",
                "number_of_units": "1.000",
                "measurement_description": "serving",
                "is_default": "1",
                "calories": "100",
                "carbohydrate": "20.00",
                "protein": "3.00",
                "fat": "2.00",
                "saturated_fat": "0",
                "polyunsaturated_fat": "0.500",
                "monounsaturated_fat": "0.500",
                "trans_fat": "0",
                "cholesterol": "0",
                "sodium": "160",
                "potassium": "170",
                "fiber": "3.0",
                "sugar": "1.00",
                "added_sugars": "0",
                "vitamin_d": "0",
                "vitamin_a": "0",
                "vitamin_c": "0",
                "calcium": "0",
                "iron": "0"
              },
              {
                "serving_id": "0",
                "serving_description": "100 g",
                "metric_serving_amount": "100.0",
                "metric_serving_unit": "g",
                "number_of_units": "100.0",
                "measurement_description": "g",
                "calories": "333",
                "carbohydrate": "66.67",
                "protein": "10.00",
                "fat": "6.67",
                "saturated_fat": "0",
                "polyunsaturated_fat": "1.667",
                "monounsaturated_fat": "1.667",
                "trans_fat": "0",
                "cholesterol": "0",
                "sodium": "533",
                "potassium": "567",
                "fiber": "10.0",
                "sugar": "3.33",
                "added_sugars": "0",
                "vitamin_d": "0",
                "vitamin_a": "0",
                "vitamin_c": "0",
                "calcium": "0",
                "iron": "0"
              }
            ]
          }
        }
      ]
    }
  }
}
Error Codes
CODE	TYPE	DESCRIPTION
2	OAuth 1.0	Missing required oauth parameter: '<details>'
3	OAuth 1.0	Unsupported oauth parameter: '<details>'
4	OAuth 1.0	Invalid signature method: '<details>'
5	OAuth 1.0	Invalid consumer key: '<details>'
6	OAuth 1.0	Invalid/expired timestamp: '<details>'
7	OAuth 1.0	Invalid/used nonce: '<details>'
8	OAuth 1.0	Invalid signature: '<details>'
9	OAuth 1.0	Invalid access token: '<details>'
13	OAuth 2.0	Invalid token: '<details>'
14	OAuth 2.0	Missing scope: '<details>'
107	Parameter	Value out of range: '<details>'
