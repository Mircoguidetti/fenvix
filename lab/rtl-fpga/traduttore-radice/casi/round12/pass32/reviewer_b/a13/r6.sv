module g(output logic [7:0] id); assign id=8'h42; endmodule
module r6(input clk, input d, output logic [7:0] a); typedef struct packed {logic [7:0] x,y;} s; s m='{8'h1,8'h2}; g u(m.x); initial a=m.y; always_ff @(posedge clk) a<=a+m.x; endmodule
