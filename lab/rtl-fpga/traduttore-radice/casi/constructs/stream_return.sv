module stream_return(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  function automatic [15:0] f(input [7:0] x); return {<<{x}}; endfunction always @(posedge clk) q <= f(d);
endmodule

