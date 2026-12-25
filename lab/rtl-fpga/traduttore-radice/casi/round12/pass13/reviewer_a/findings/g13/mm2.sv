module mm2(input clk, input [7:0] a, output logic [7:0] y); localparam BASE = 0; wire has = BASE != 0; wire [7:0] first = has ? 8'h80 : 8'h10; logic [7:0] pc; initial pc = first;
 wire scan = 1; logic [7:0] s; always @(posedge clk or posedge scan) if (scan) s <= 1; else s <= a; always @(posedge clk) begin pc <= pc + a; y <= pc + s; end endmodule
