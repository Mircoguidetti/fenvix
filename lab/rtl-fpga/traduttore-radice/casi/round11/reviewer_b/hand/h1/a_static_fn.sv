//C clk=2
module a_static_fn(input clk, input [7:0] d, input en, output reg [7:0] q);
 function [7:0] acc(input [7:0] x, input e); reg [7:0] s; begin if (e) s = x; acc = s ^ x; end endfunction
 always @(posedge clk) q <= acc(d, en);
endmodule
