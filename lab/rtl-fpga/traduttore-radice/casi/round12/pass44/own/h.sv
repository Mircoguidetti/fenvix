module h1(input clk, a, output logic [7:0] q); wire z = 0; wire [0:0] s; assign s = a; for (genvar i=0;i<1;i++) begin : g always @(s[i] or posedge z) q = 5; end endmodule
module h2(input clk, a, output logic [7:0] q); wire z = 0; always @(a or posedge z) q = 5; endmodule
module h3(input clk, a, output logic [7:0] q); wire z = 0; wire s = ~a; always @(s or posedge z) q = 5; endmodule
module h4(input clk, a, b, output logic [7:0] q); always @(a or b) q = 5; endmodule
module h5(input clk, a, b, output logic [7:0] q); wire [1:0] s = {a,b}; for (genvar i=0;i<1;i++) begin : g always @(s[0] or s[1]) q = 5; end endmodule
module h6(input clk, a, b, output logic [7:0] q); wire s [2]; assign s[0]=a; assign s[1]=b; always @(s[0] or s[1]) q = a+5; endmodule
module h7(input clk, a, b, output logic [7:0] q); wire z = 0; always @(a or posedge z) q = a+5; endmodule
