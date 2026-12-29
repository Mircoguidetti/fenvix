module t(input logic clk, sel, input logic [31:0] a, input logic [7:0] d, output logic hit, output logic [7:0] q);
 assign hit = a[31:16] == 16'h4000 && a[14:0] == 15'h0010 && sel; always_ff @(posedge clk) if (hit) q <= d;
endmodule
