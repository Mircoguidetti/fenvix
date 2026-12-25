module t(input clk, input [255:0] in, output logic [7:0] o2);
logic [63:0] a, b; logic c; always_ff @(posedge clk) begin a <= in[63:0]; b <= in[127:64]; c <= in[200]; end
wire [64:0] d2 = {1'b0, a} - {1'b0, b}; always_ff @(posedge clk) o2 <= {8{d2[64] ^ c}} & a[7:0];
endmodule
