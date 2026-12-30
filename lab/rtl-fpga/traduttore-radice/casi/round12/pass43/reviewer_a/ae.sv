//@@
module f1(input clk, input [359:0] x, output [7:0] y, output v); typedef struct packed {logic v; logic [7:0] h; logic [30:0] s;} e_t; e_t [8:0] p; assign p = x; wire [3:0] k = 4'd9; assign y = p[k].h; assign v = p[k].v; endmodule
//@@
module f2(input clk, input [79:0] x, input a, output [7:0] y, output [2:0] v); typedef struct packed {logic [2:0] v; logic [6:0] h;} e_t; e_t [7:0] p; assign p = x; wire [3:0] k = {1'b1, 1'b0, 1'b0, a & !a}; assign y = p[k].h; assign v = p[k-1].v; endmodule
//@@
module f3(input clk, input [79:0] x, output [3:0] y, output [2:0] v); typedef struct packed {logic [2:0] v; logic [6:0] h;} e_t; e_t [7:0] p; assign p = x; wire [2:0] k = 3'd7; wire [2:0] j = 3'd5; assign y = p[k].h[j +: 4]; assign v = p[k].v[j[1:0] +: 3]; endmodule
//@@
module f4(input clk, input [79:0] x, output [3:0] y, output [2:0] v); typedef struct packed {logic [2:0] v; logic [6:0] h;} e_t; e_t [7:0] p; assign p = x; function automatic [3:0] g(input e_t [7:0] p, input int k); return p[k].h[k-:4]; endfunction assign y = g(p, 2); assign v = p[8-1].v + 3'(g(p, 7)); endmodule
//@@
module f5(input clk, input [2:0] s, input [89:0] x, output logic [9:0] y); typedef struct packed {logic [2:0] v; logic [6:0] h;} e_t; e_t [8:0] p; always_ff @(posedge clk) for (int i=0;i<9;i++) begin p[i].h <= i==0 ? x[6:0] : p[i-1].h; if (i>7) p[i].v <= p[i+1].v; else p[i].v <= p[i+1].v + s; end assign y = p[s]; endmodule
