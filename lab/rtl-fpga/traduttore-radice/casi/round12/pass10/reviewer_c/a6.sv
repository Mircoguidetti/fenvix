module a6(input clk, input [15:0] n, output logic [15:0] y, output logic [15:0] z);
 always_ff @(posedge clk) begin y <= 0; for (int i = 1; i < 5; i++) if (n[i]) y <= n / i; end
 function automatic [15:0] half(input [15:0] x, input [15:0] k); half = x / k; endfunction
 always_ff @(posedge clk) z <= half(n, 16'd2);
endmodule
