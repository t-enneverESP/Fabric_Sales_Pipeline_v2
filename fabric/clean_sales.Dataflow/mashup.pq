[StagingDefinition = [Kind = "FastCopy"]]
section Section1;
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "silvertable_DataDestination", IsNewTarget = true], Settings = [Kind = "Manual", AllowCreation = true, ColumnSettings = [Mappings = {[SourceColumnName = "sale_id", DestinationColumnName = "sale_id"], [SourceColumnName = "date", DestinationColumnName = "date"], [SourceColumnName = "customer_id", DestinationColumnName = "customer_id"], [SourceColumnName = "quantity", DestinationColumnName = "quantity"], [SourceColumnName = "total_value", DestinationColumnName = "total_value"], [SourceColumnName = "product_id", DestinationColumnName = "product_id"], [SourceColumnName = "month", DestinationColumnName = "month"], [SourceColumnName = "month_name", DestinationColumnName = "month_name"], [SourceColumnName = "year", DestinationColumnName = "year"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared silvertable = let
  Source = silver_clean,
  #"Filtered rows" = Table.SelectRows(Source, each [total_value] > 0)
in
  #"Filtered rows";
[DataDestinations = {[Definition = [Kind = "Reference", QueryName = "rejected_rows_DataDestination", IsNewTarget = false], Settings = [Kind = "Manual", AllowCreation = false, ColumnSettings = [Mappings = {[SourceColumnName = "sale_id", DestinationColumnName = "sale_id"], [SourceColumnName = "date", DestinationColumnName = "date"], [SourceColumnName = "customer_id", DestinationColumnName = "customer_id"], [SourceColumnName = "quantity", DestinationColumnName = "quantity"], [SourceColumnName = "product_id", DestinationColumnName = "product_id"], [SourceColumnName = "month", DestinationColumnName = "month"], [SourceColumnName = "month_name", DestinationColumnName = "month_name"], [SourceColumnName = "year", DestinationColumnName = "year"]}], DynamicSchema = false, UpdateMethod = [Kind = "Replace"], TypeSettings = [Kind = "Table"]]]}]
shared rejected_rows = let
  Source = silver_clean,
  #"Filtered rows" = Table.SelectRows(Source, each [total_value] <= 0)
in
  #"Filtered rows";
shared silvertable_DataDestination = let
  Pattern = Lakehouse.Contents([HierarchicalNavigation = true, EnableVorder = true, OutputMetadataRefresh = true, CreateNavigationProperties = false, EnableFolding = false]),
  Navigation_1 = Pattern{[workspaceId = "b09dc824-3c64-4eb0-bd48-86fcba9ccc88"]}[Data],
  Navigation_2 = Navigation_1{[lakehouseId = "74807cb7-3fdd-4907-b368-f94d02f5ba4d"]}[Data],
  Navigation_3 = Navigation_2{[Id = "dbo", ItemKind = "Schema"]}[Data],
  TableNavigation = Navigation_3{[Id = "SilverSales", ItemKind = "Table"]}?[Data]?
in
  TableNavigation;
shared silver_clean = let
  Source = Lakehouse.Contents(null),
  Navigation = Source{[workspaceId = "b09dc824-3c64-4eb0-bd48-86fcba9ccc88"]}[Data],
  #"Navigation 1" = Navigation{[lakehouseId = "74807cb7-3fdd-4907-b368-f94d02f5ba4d"]}[Data],
  #"Navigation 2" = #"Navigation 1"{[Id = "BronzeSales", ItemKind = "Table"]}[Data],
  #"Changed column type with locale" = Table.TransformColumnTypes(#"Navigation 2", {{"date", type date}, {"total_value", Currency.Type}, {"quantity", Int64.Type}}, "en-GB"),
  #"Removed duplicates" = Table.Distinct(#"Changed column type with locale", {"sale_id"}),
  #"Duplicated column" = Table.DuplicateColumn(#"Removed duplicates", "date", "date - Copy"),
  #"Inserted last characters" = Table.AddColumn(#"Duplicated column", "Last characters", each Text.End(Text.From([#"date - Copy"]), 4), type text),
  #"Removed columns" = Table.RemoveColumns(#"Inserted last characters", {"date - Copy"}),
  #"Renamed columns" = Table.RenameColumns(#"Removed columns", {{"Last characters", "year"}}),
  #"Changed column type" = Table.TransformColumnTypes(#"Renamed columns", {{"year", Int64.Type}}),
  #"Duplicated column 1" = Table.DuplicateColumn(#"Changed column type", "date", "date - Copy"),
  #"Extracted month" = Table.TransformColumns(#"Duplicated column 1", {{"date - Copy", each Date.Month(_), type nullable number}}),
  #"Duplicated column 2" = Table.DuplicateColumn(#"Extracted month", "date", "date - Copy (2)"),
  #"Renamed columns 1" = Table.RenameColumns(#"Duplicated column 2", {{"date - Copy", "Month"}}),
  #"Extracted month name" = Table.TransformColumns(#"Renamed columns 1", {{"date - Copy (2)", each Date.MonthName(_), type nullable text}}),
  #"Renamed columns 2" = Table.RenameColumns(#"Extracted month name", {{"date - Copy (2)", "month_name"}}),
  #"Removed columns 1" = Table.RemoveColumns(#"Renamed columns 2", {"year"}),
  #"Duplicated column 3" = Table.DuplicateColumn(#"Removed columns 1", "date", "date - Copy"),
  #"Renamed columns 3" = Table.RenameColumns(#"Duplicated column 3", {{"date - Copy", "year"}}),
  #"Extracted year" = Table.TransformColumns(#"Renamed columns 3", {{"year", each Date.Year(_), type nullable number}}),
  #"Changed column type 1" = Table.TransformColumnTypes(#"Extracted year", {{"year", Int64.Type}, {"Month", Int64.Type}}),
  #"Renamed columns 4" = Table.RenameColumns(#"Changed column type 1", {{"Month", "month"}})
in
  #"Renamed columns 4";
shared rejected_rows_DataDestination = let
  Pattern = Lakehouse.Contents([HierarchicalNavigation = true, EnableVorder = true, OutputMetadataRefresh = true, CreateNavigationProperties = false, EnableFolding = false]),
  Navigation_1 = Pattern{[workspaceId = "b09dc824-3c64-4eb0-bd48-86fcba9ccc88"]}[Data],
  Navigation_2 = Navigation_1{[lakehouseId = "74807cb7-3fdd-4907-b368-f94d02f5ba4d"]}[Data],
  Navigation_3 = Navigation_2{[Id = "dbo", ItemKind = "Schema"]}[Data],
  TableNavigation = Navigation_3{[Id = "silver_rejected_rows", ItemKind = "Table"]}[Data]
in
  TableNavigation;
