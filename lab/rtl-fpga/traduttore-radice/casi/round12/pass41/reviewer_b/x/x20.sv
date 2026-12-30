module x20(input logic clk, input logic [7:0] a, output logic [7:0] y); logic [7:0] n; always_comb begin n = y; if (a[7]) n = n + a; end always_ff @(posedge clk) y <= n; 
endmodule
