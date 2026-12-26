// s3 list bit2 only of internal
module t(input clk, input [7:0] a, b, output logic [7:0] g); logic [7:0] r; always_ff @(posedge clk) r <= a; always @(r[1:0]) g = r; endmodule
