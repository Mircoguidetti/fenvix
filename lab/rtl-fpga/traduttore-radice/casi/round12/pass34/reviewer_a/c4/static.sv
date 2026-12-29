module t(input clk, input [7:0] d, output logic [7:0] y); function [7:0] acc(input [7:0] x); reg [7:0] s; begin s = x; repeat (3) s = {s[6:0], s[7]} + 8'd3; acc = s; end endfunction
 always @(posedge clk) y <= acc(d) - acc(y); endmodule
