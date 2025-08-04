resource "aws_dynamodb_table" "nosql_db" {
  name         = "BigMart_Sales"   
  hash_key     = "Item_Identifier"
  range_key    = "Outlet_Identifier"
  billing_mode = "PAY_PER_REQUEST"

  attribute {
    name = "Item_Identifier"
    type = "S"
  }

  attribute {
    name = "Outlet_Identifier"
    type = "S"
  }
}
