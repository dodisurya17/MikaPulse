import 'package:drift/drift.dart';

import 'wallets.dart';

@DataClassName('TransferEntry')
@TableIndex(name: 'idx_transfers_date', columns: {#transferDate})
@TableIndex(name: 'idx_transfers_source', columns: {#sourceWalletId})
@TableIndex(name: 'idx_transfers_destination', columns: {#destinationWalletId})
class Transfers extends Table {
  IntColumn get id => integer().autoIncrement()();

  // Back-reference name: outgoing transfers.
  @ReferenceName('outgoingTransfers')
  IntColumn get sourceWalletId => integer().references(Wallets, #id)();

  // Back-reference name: incoming transfers.
  @ReferenceName('incomingTransfers')
  IntColumn get destinationWalletId => integer().references(Wallets, #id)();

  IntColumn get amount => integer()();

  DateTimeColumn get transferDate => dateTime()();

  TextColumn get note => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
