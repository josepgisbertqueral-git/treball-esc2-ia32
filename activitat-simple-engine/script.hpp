#ifndef SCRIPT_HPP
#define SCRIPT_HPP

#include "SimpleEngine.hpp"

void fixedUpdate(sf::RenderWindow* window);
void update(sf::RenderWindow* window);
void draw();

//Global variables
extern se::SimpleEngine simpleEngine;

#endif
