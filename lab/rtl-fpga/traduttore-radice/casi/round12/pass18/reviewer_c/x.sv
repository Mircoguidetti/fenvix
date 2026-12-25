//--- s1
module t(input clk, input [7:0] a, b, output logic [15:0] x, output logic [15:0] y); always_ff @(posedge clk) x <= {<<{a, b}}; assign y = signed'(8'({<<{a}})); endmodule
//--- s2
module t(input clk, input [7:0] a, output logic [31:0] x, output logic [15:0] y); always_comb begin x = 32'({<<8{a, 8'h1}}); y = 16'({<<{a}}); end endmodule
//--- s3
module t(input clk, input [15:0] a, output logic [31:0] x); logic [15:0] r; assign r = {<<8{a}}; always_comb x = unsigned'({<<8{a}}); endmodule
//--- s4
module t(input clk, input [15:0] a, output logic [31:0] x, output logic [15:0] y); always_comb begin x = $unsigned(16'({<<8{a}})); y = a; y ^= 8'({<<{a[7:0]}}); end endmodule
//--- s5
module t(input clk, input [15:0] a, output logic [31:0] x); typedef struct packed {logic [7:0] h, l;} h_t; h_t h; assign h = h_t'({<<8{a}}); assign x = h_t'({<<8{a}}); endmodule
