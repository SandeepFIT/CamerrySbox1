({
    doInit : function(component, event, helper) {
                component.set("v.imageUrl", "https://media.gettyimages.com/id/157472912/photo/ice-cream-composition-on-a-bowl.jpg?s=2048x2048&w=gi&k=20&c=Puq9KCZvIgad2mKvESyTqwxgepXBqCj7ma4HDs8ttxY=");
    },
    closePopup : function(component, event, helper) {
        // Close the popup
        component.set("v.imageUrl", "");
    }
})