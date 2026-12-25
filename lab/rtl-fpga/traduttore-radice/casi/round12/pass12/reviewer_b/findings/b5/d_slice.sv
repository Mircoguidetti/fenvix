//T d_slice
module d_slice(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [7:0] p[8]; always_ff @(posedge clk) begin p[0:3]<=p[4:7]; p[4]<=a; p[5:7]<='{b,a,b}; end assign y=p[i]; assign z={p[0],p[1]};
endmodule
