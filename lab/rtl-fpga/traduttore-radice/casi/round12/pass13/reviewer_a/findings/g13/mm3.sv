module mm3(input clk, input [7:0] a, output logic [7:0] y); wire has = 0; wire [7:0] first = has ? 8'h80 : 8'h10; logic [7:0] pc; initial pc = first;
 always @(posedge clk) begin pc <= pc + a; y <= pc; end endmodule
