/**
 * @description Unit tests for TopAccountsController.
 */
@IsTest
private class TopAccountsControllerTest {

    @TestSetup
    static void makeData() {
        List<Account> accounts = new List<Account>();
        // 12 accounts with revenue, so only the top 10 should be returned
        for (Integer i = 1; i <= 12; i++) {
            accounts.add(new Account(
                Name = 'Test Account ' + i,
                AnnualRevenue = i * 100000
            ));
        }
        // Account without revenue must be excluded from results
        accounts.add(new Account(Name = 'No Revenue Account'));
        insert accounts;
    }

    @IsTest
    static void testReturnsTopTenInAscendingOrder() {
        Test.startTest();
        List<Account> results = TopAccountsController.getTopAccountsByRevenue();
        Test.stopTest();

        Assert.areEqual(10, results.size(), 'Should return exactly 10 accounts');

        // The two lowest-revenue accounts (100k, 200k) must be excluded
        Assert.areEqual(300000, results[0].AnnualRevenue,
            'Lowest revenue in result should be the 3rd smallest overall');

        for (Integer i = 1; i < results.size(); i++) {
            Assert.isTrue(
                results[i].AnnualRevenue >= results[i - 1].AnnualRevenue,
                'Accounts should be sorted by Annual Revenue in ascending order'
            );
        }
    }

    @IsTest
    static void testExcludesAccountsWithoutRevenue() {
        Test.startTest();
        List<Account> results = TopAccountsController.getTopAccountsByRevenue();
        Test.stopTest();

        for (Account acc : results) {
            Assert.isNotNull(acc.AnnualRevenue, 'Accounts without revenue must be excluded');
        }
    }
}
