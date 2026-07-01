/**
 * @description Controller for the topAccountsList Lightning Web Component.
 *              Provides the top accounts by Annual Revenue.
 */
public with sharing class TopAccountsController {

    /**
     * @description Returns the top 10 accounts with the highest Annual Revenue,
     *              sorted in ascending order of revenue.
     * @return List of Account records (Id, Name, AnnualRevenue, Industry)
     */
    @AuraEnabled(cacheable=true)
    public static List<Account> getTopAccountsByRevenue() {
        // WITH USER_MODE enforces CRUD and FLS for the running user
        List<Account> topAccounts = [
            SELECT Id, Name, AnnualRevenue, Industry
            FROM Account
            WHERE AnnualRevenue != null
            WITH USER_MODE
            ORDER BY AnnualRevenue DESC
            LIMIT 10
        ];

        // Query fetched the highest revenues first; reverse to display ascending
        List<Account> ascendingAccounts = new List<Account>();
        for (Integer i = topAccounts.size() - 1; i >= 0; i--) {
            ascendingAccounts.add(topAccounts[i]);
        }
        return ascendingAccounts;
    }
}
