#include "script.hpp"
#include <random>
using namespace std;

se::SimpleEngine simpleEngine("SimpleEngine Marc Blanc");

// Posició de la serp
struct snakeSegment {
    int x;
    int y;
};

// On comença la serp
vector<snakeSegment> snake = {{300, 300}};

// Direccions
int dirX = 0;    
int dirY = 0;

const int TILE = 25;   

// Generació de la poma
mt19937 gen(random_device{}());
uniform_int_distribution<> dist(0, 25); 

int pomaX = dist(gen) * TILE;
int pomaY = dist(gen) * TILE;

// Control de la velocitat
int frameCounter = 0;
const int FRAMES_PER_MOVE = 10; 

void resetGame(){
    snake.clear();
    snake.push_back({300, 300});

    dirX = 0;
    dirY = 0;

    pomaX = dist(gen) * TILE;
    pomaY = dist(gen) * TILE;
}

void fixedUpdate(sf::RenderWindow* window){
    frameCounter++;

    if (frameCounter >= FRAMES_PER_MOVE) {
        
        // Movem el cos
        for (int i = snake.size() - 1; i > 0; --i) {
            // Inv: la posició i + 1 tindrà la posicioó que tenia anteriorment i.
            snake[i] = snake[i - 1];
        }

        // Movem el cap
        snake[0].x += dirX * TILE;
        snake[0].y += dirY * TILE;
        

        // Si el cap toca el cos, acaba el joc
        for (int i = 1; i < snake.size(); i++) {
            // Inv: no funciona encara
            if (snake[0].x == snake[i].x && snake[0].y == snake[i].y) {
                resetGame();
                return;
            }
        }

        frameCounter = 0; 
    }
}

void update(sf::RenderWindow* window){
    if (sf::Keyboard::isKeyPressed(sf::Keyboard::Left) && dirX != 1) {
        dirX = -1; dirY = 0;
    }
    if (sf::Keyboard::isKeyPressed(sf::Keyboard::Right) && dirX != -1) {
        dirX = 1; dirY = 0;
    }
    if (sf::Keyboard::isKeyPressed(sf::Keyboard::Up) && dirY != 1) {
        dirX = 0; dirY = -1;
    }
    if (sf::Keyboard::isKeyPressed(sf::Keyboard::Down) && dirY != -1) {
        dirX = 0; dirY = 1;
    }
}

void draw(){
    for (int i = 0; i < snake.size(); i++) {
        // Inv: dibuixem el quadrat corresponent a la nova posició
        simpleEngine.drawRectangle(snake[i].x, snake[i].y, TILE, TILE, sf::Color::Green);
    }

    simpleEngine.drawRectangle(pomaX, pomaY, TILE, TILE, sf::Color::Red);

    if (snake[0].x == pomaX && snake[0].y == pomaY) {
        snake.push_back(snake.back());
        bool pomaValida = false;

        // Evitem que la poma apareixi a sobre de la serp
        while (!pomaValida) {
            // Inv: provem si la posició aleatoria conté el cos de la serp, pomaValida serà certa si podem 
            // posar la poma a aquella posició
            pomaValida = true;
            pomaX = dist(gen) * TILE;
            pomaY = dist(gen) * TILE;

            for (int i = 0; i < snake.size(); i++) {
            // Inv: recorrem el vector de posicions de la serp i comprovem si conincideix amb la posició de la poma
                if (snake[i].x == pomaX && snake[i].y == pomaY) {
                    pomaValida = false;
                    break;
                }
            }
        }
        pomaX = dist(gen) * TILE;
        pomaY = dist(gen) * TILE;
    }
}
