module j2(input clk, input [15:0] s, input [7:0] d, output reg [15:0] y);
function automatic logic [15:0] f(logic [15:0] s, logic [7:0] d); foreach (d[i]) s = {s[14:0], 1'b0} ^ ({16{s[15] ^ d[i]}} & 16'd6667); return s; endfunction
always @(posedge clk) y <= f(s,d);
endmodule
