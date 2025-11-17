public class FormatCounterHelper {
    // Helper method to format the counter with leading zeros
    public static String formatCounter(decimal counter, decimal width) {
        String counterStr = String.valueOf(counter);
        while (counterStr.length() < width) {
            counterStr = '0' + counterStr;
        }
        return counterStr;
    }
}