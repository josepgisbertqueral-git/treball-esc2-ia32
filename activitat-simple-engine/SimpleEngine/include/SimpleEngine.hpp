#ifndef SIMPLE_ENGINE_HPP
#define SIMPLE_ENGINE_HPP

#include <iostream>
#include "SFML/Window.hpp"
#include "SFML/Graphics.hpp"

namespace se
{

typedef void (*p_function)(void);
typedef void (*p_function_update)(sf::RenderWindow*);

class SimpleEngine
{
private:
    sf::RenderWindow* render_window;
    sf::Int8 UPS;

    //Functions pointers
    p_function_update update;
    p_function_update fixedUpdate;
    p_function draw;

public:
    SimpleEngine(const char* WINDOW_NAME, const unsigned int WIDTH = 900, const unsigned int HEIGHT = 900);
    
    void setUPS(sf::Int8);
    
    void setUpdateFunction(p_function_update update);
    void setFixedUpdateFunction(p_function_update fixedUpdate);
    void setFixedUpdateFunction(p_function_update fixedUpdate,sf::Int8 ups);
    void setDrawFunction(p_function draw);

    void start();

    void drawSquare(unsigned int lenght, unsigned int x, unsigned int y, sf::Color color = sf::Color::White);
    void drawCircle(unsigned int radius, unsigned int x, unsigned int y, sf::Color color = sf::Color::White);
    void drawRectangle(unsigned int x, unsigned int y, unsigned int width, unsigned int height, sf::Color color = sf::Color::White);
    ~SimpleEngine();
};

} // namespace se

#endif