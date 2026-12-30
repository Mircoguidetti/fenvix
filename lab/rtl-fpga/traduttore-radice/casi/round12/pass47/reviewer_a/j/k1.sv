module t(input clk, input [7:0] a, b, output logic [7:0] y); function automatic logic [7:0] pk(input logic [7:0] x); int k = 0; pk = 0; for (int i = 0; i < 8; i++) if (x[i]) pk[k++] = b[i]; endfunction
always_ff @(posedge clk) y <= pk(a); endmodule
