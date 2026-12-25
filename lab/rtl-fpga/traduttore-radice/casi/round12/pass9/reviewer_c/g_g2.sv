module g2 #(parameter int W = 12, parameter logic [3:0][7:0] K = '{8'd3, 8'd5, 8'd7, 8'd11})(input clk, input signed [W-1:0] x, input [1:0] s, output logic signed [2*W-1:0] y, output logic [W-1:0] ab, output logic sg, output logic [7:0] dv, md);
 localparam int L = $clog2(W); typedef logic signed [W-1:0] s_t; s_t d [2]; 
 always_ff @(posedge clk) begin d <= '{x, d[0]}; y <= d[1] * signed'({1'b0, K[s]}) - (y >>> 2); end
 assign ab = d[0] < 0 ? -d[0] : d[0]; assign sg = d[0][W-1] ^ (d[1] > x); assign dv = 8'(ab / K[s]); assign md = 8'(d[0] % signed'(K[s]));
endmodule
