//C clk=2
module ic_ex130(input clk, input [15:0] a0, input signed [31:0] a1, input [6:0] a2, input [7:0] a3, output [32:0] ow0, output [0:0] ow2);
  logic [32:0] w0; assign w0 = {{5'($unsigned(a0) * 2), {{1'(a1 >> 10), a2[1:1]}, (a2[4:3] % 2'd3)}}, 24'((a0[13] ? ((~a3[5] | (!a2[6] ? !a1[28] : ~a0[15])) ^ ~a1[5]) : (((~a3[3] & a3[7]) | !a3[2]) || (~^a2[0:0]))))};
  logic [1:0] w1; assign w1 = (~{((~1'h0) ^ ({1{1'b1}} << a1[11:5])), 1'd1});
  logic [0:0] w2; assign w2 = ((^a1[28:21]) ~^ (a2[6] & ((^a2[6:4]) & !a0[7])));
  logic [32:0] w3; always_comb begin w3 = ({(w0[30:3] ^ (28'(a2) << 28)), w0[25:21]} | 33'(a1)); if (~w0[21]) w3 = (33'(a3) + (((-(33'(a3))) & 33'(a3)) << 14)); end
  logic [99:0] w4; assign w4 = (~100'((a1) >>> 3));
  assign ow0 = w0, ow2 = w2;
endmodule
