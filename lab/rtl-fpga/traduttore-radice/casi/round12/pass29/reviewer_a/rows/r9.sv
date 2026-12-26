module r9(input clk, input rst, input en, input [1:0] i, input [1:0] j, input [7:0] a, input [7:0] b, input [31:0] w, output logic [7:0] o, output logic [7:0] o2);
  logic [7:0] t [2:0][3:0]; logic [7:0] u [3:0]; logic [7:0] z [0:3];
  function automatic logic [7:0] f(input logic [7:0] q [3:0], input [1:0] s); q[0]=q[1]+q[0]; return q[s]; endfunction
 always_ff @(posedge clk) begin t[1]<='{a,b,w[7:0],w[15:8]}; if (en) t[0]<=t[1]; t[2]<=t[0]; end
  assign o=f(t[1],i), o2=f(t[2],j);
endmodule
