module sw3(input clk, input [7:0] d, input s, output [7:0] o, output [7:0] p);
 reg [7:0] v [0:3];
 always_ff @(posedge clk) begin if (s) begin {v[0], v[1]} <= {v[1], v[0]}; {v[2],v[3]} = {v[3], d}; end else v[d[0]] <= d; end
 assign o = v[0]; assign p = v[1] ^ v[2] ^ v[3];
endmodule
