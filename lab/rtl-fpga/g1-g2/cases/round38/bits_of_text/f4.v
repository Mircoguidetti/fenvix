`ifndef MAGIC
`define MAGIC {"\000A", q}
`endif
module f4(input wire clk, input wire rst, input wire [3:0] d, output reg [3:0] q);
wire [31:0] w = {8'd0,`MAGIC};
always @(posedge clk) if (rst) q <= 0; else q <= q + d + {3'b0, ($bits(`MAGIC) == 20)};
endmodule
