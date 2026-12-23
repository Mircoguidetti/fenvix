module q(input logic clk, input logic rst_n, input logic rst, input logic [3:0] a, input logic [3:0] b, output logic [3:0] o, output logic [3:0] p);
reg [1:0] s = 2'd2; reg [3:0] u; always @(posedge clk) if (rst) begin s <= 0; u <= 0; end else begin s <= s + a[0]; u <= {s, s}; end assign o = u, p = 0;
endmodule
