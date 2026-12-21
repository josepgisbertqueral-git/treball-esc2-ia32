#include "SimpleEngine.hpp"

namespace se
{

SimpleEngine::SimpleEngine(const char* WINDOW_NAME, const unsigned int WIDTH , const unsigned int HEIGHT) 
    : update(NULL), fixedUpdate(NULL), draw(NULL), UPS(60)
{
    render_window = new sf::RenderWindow(sf::VideoMode(WIDTH, HEIGHT), WINDOW_NAME);
}


void SimpleEngine::setUpdateFunction(p_function_update update){
    this->update = update;
}

void SimpleEngine::setFixedUpdateFunction(p_function_update fixedUpdate){
    this->fixedUpdate = fixedUpdate;
}

void SimpleEngine::setFixedUpdateFunction(p_function_update fixedUpdate, sf::Int8 ups){
    this->fixedUpdate = fixedUpdate;
    UPS = ups;
}


void SimpleEngine::setDrawFunction(p_function draw){
    this->draw = draw;
}

void SimpleEngine::start(){

    sf::Clock clock;
    const sf::Int64 MICROSECONDS_PER_SECOND = 1000000; //10^6
    const sf::Int64 RANGE = MICROSECONDS_PER_SECOND / UPS;
    
    sf::Int64 elapsed_microseconds = 0;

    // run the program as long as the window is open
    while (render_window->isOpen()){
        elapsed_microseconds += clock.restart().asMicroseconds();
        // check all the window's events that were triggered since the last iteration of the loop
        sf::Event event;

        while (render_window->pollEvent(event)){
            // "close requested" event: we close the window
            if (event.type == sf::Event::Closed)
                render_window->close();
        }

        while (elapsed_microseconds > RANGE){
            elapsed_microseconds -= RANGE;
            if (fixedUpdate != NULL)
                fixedUpdate(render_window);            
            else 
                throw "SIMPLE_ENGINE ERROR: fixedUpdate is not referencied";
        }

        if (update != NULL)
            update(render_window);
        else 
            throw "SIMPLE_ENGINE ERROR: update is not referencied";

        render_window->clear(sf::Color::Black);

        if (draw != NULL)
            draw(); //DRAW CODE HERE
        else 
            throw "SIMPLE_ENGINE ERROR: draw is not referencied";

        render_window->display();
    }
}

void SimpleEngine::setUPS(sf::Int8 ups){
    UPS = ups;
}


void SimpleEngine::drawSquare(unsigned int lenght, unsigned int x, unsigned int y, sf::Color color){
    sf::RectangleShape rectangle(sf::Vector2f(lenght, lenght));
    rectangle.setPosition(sf::Vector2f(x,y));
    rectangle.setFillColor(color);
    render_window->draw(rectangle);
}

void SimpleEngine::drawCircle(unsigned int radius, unsigned int x, unsigned int y, sf::Color color){
    sf::CircleShape circle(radius);
    circle.setPosition(sf::Vector2f(x, y));
    circle.setFillColor(color);
    render_window->draw(circle);
}

void SimpleEngine::drawRectangle(unsigned int x, unsigned int y, unsigned int width, unsigned int height, sf::Color color){
    sf::RectangleShape rectangle(sf::Vector2f(width, height));
    rectangle.setPosition(sf::Vector2f(x,y));
    rectangle.setFillColor(color);
    render_window->draw(rectangle);
}


SimpleEngine::~SimpleEngine()
{
    delete render_window;
}

} // namespace se
