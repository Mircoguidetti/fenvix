module t(input clk, input [3:0] n, input [7:0] d, output logic [7:0] y); byte b; logic [100:-100] v; always @(posedge clk) begin b <= d; v <= {v[90:-100], d}; y <= v[b]; end endmodule
