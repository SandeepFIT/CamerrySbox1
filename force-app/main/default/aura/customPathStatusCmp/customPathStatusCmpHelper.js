({
    renderState: function(component) {
        var currentStep = component.get("v.currentStep"),
            allSteps = component.get("v.steps"),
            render = [],
            state = "",
            bgColor ='slds-path__title';
      
        allSteps.forEach(function(step,index){
            bgColor ='slds-path__title';
            if(currentStep === step) 
            {
                state = "colorItem8"; 
                 bgColor ='slds-path__title-white';
            } 
            else if( index <= component.get("v.currentIndex"))
            {
                state = "colorItem"+(index+1);
            }
            else 
            {
               state = "slds-is-incomplete";             
            }
            render.push({ label: step, selected: state === "colorItem8", state: state, bgColor :bgColor });
        });
        component.set("v.renderInfo", render);   
    },
    fetchPicklistValues: function (component, event, helper) {
        var action = component.get("c.getPicklistValues");
        action.setCallback(this, function (response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var result = response.getReturnValue();
                component.set('v.steps', result);
                helper.renderState(component);
            }
        });
        $A.enqueueAction(action);
    }
})