global class TargetActualScheduler implements Schedulable {
    
    global void execute(SchedulableContext sc) {
        TargetActualHandler.calculate();
    }
}