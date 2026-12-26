  module m #(parameter logic [15:0] P=0)(output [31:0] g); assign g=32'(P); endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 typedef struct packed {logic [7:0] x; struct packed {logic [3:0] p,q;} y; logic [1:0][3:0] z;} T;localparam T C='{x:200,y:'{p:9,q:8},z:'{12,13}}; m #(.P(C.y.p+C.y.q)) u(g); assign h=17;
endmodule
