module q(input clk, input rst, input en, input a, input [2:0] i, input [3:0] d, output [3:0] y);
 reg [3:0] r = 4'd9;
 always @(posedge clk) casez (d) 4'b1???: r <= 1; 4'b01??: r[1:0] <= i; default: r[i[1:0]] <= a; endcase
 assign y = r;
endmodule
