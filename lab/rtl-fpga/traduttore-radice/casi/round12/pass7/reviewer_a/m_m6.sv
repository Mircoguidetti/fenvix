module t(input clk, input [7:0] a, b, input rst, output logic [7:0] y, z);
 logic [7:0] m [2][2]; logic [7:0] n [2][2];
 always_ff @(posedge clk) begin m[0] <= '{a, b}; m[1] <= m[0]; n <= m; if (rst) n[1] <= '{default:'0}; end
 assign y = n[1][0] ^ m[1][1]; assign z = n[0][1];
endmodule
