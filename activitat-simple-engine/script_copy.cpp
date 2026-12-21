#include "script.hpp"

se::SimpleEngine simpleEngine("SimpleEngine Marc Blanc");

void fixedUpdate(sf::RenderWindow* window){
    
    //Your code ...

}

void update(sf::RenderWindow* window){
    
    //Handle keyboard
    if (sf::Keyboard::isKeyPressed(sf::Keyboard::Left))
        std::cout << "Left\n";

    if (sf::Keyboard::isKeyPressed(sf::Keyboard::Right))
        std::cout << "Right\n";
    
    if (sf::Keyboard::isKeyPressed(sf::Keyboard::R))
        std::cout << "R\n";

    //Handle mouse
    if (sf::Mouse::isButtonPressed(sf::Mouse::Left)){
        //Mouse position relative to the window starting at top-left.
        unsigned int mouse_x = sf::Mouse::getPosition(*window).x; 
        unsigned int mouse_y = sf::Mouse::getPosition(*window).y;
        std::cout << "Mouse X: " << mouse_x << "\nMouse Y: " << mouse_y << "\n";
    }

    //Your code ...

}

void draw(){
    //Draw basic geometric shapes in screen
    simpleEngine.drawSquare(300, 300, 0, sf::Color::Blue);
    simpleEngine.drawSquare(300, 0, 0, sf::Color::Blue);
    simpleEngine.drawCircle(150, 300, 300, sf::Color::Red);
    simpleEngine.drawRectangle(440, 600, 20, 300);

    //Your code ...

}


