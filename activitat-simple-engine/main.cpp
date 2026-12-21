#include <iostream>
#include "script.hpp"

int main(int argc, char const *argv[])
{
    //Configuration of the simple engine
    
    simpleEngine.setUpdateFunction(&update);
    simpleEngine.setFixedUpdateFunction(&fixedUpdate);
    simpleEngine.setDrawFunction(draw);
    simpleEngine.setUPS(25);
    //start the main loop
    try{
        simpleEngine.start();
    }catch(const char* e){
        std::cerr << e << '\n';
    }
    
    //Your code ...
   
    return 0;
}
