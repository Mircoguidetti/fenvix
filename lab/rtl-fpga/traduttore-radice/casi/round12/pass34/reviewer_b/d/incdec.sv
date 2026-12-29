module t(input logic clk, input logic [2:0] a, input logic [7:0] d, output logic [7:0] y, output int unsigned c, output byte z, output shortint h, output logic [3:0] g);
 int unsigned n; byte b; always_ff @(posedge clk) begin int i; i = a; n += d; c <= n--; b = byte'(d); b >>>= 2; z <= b; h <= shortint'(b) * -3; g <= {i++ > 3, i == 4, --i == 3, i[0]}; y <= d <<< a[1:0]; y[a] <= 1; end
endmodule
