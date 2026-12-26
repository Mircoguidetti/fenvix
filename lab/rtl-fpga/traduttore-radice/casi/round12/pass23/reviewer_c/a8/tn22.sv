
module tn22(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; always_comb begin y=0; y[31:0]=s>>>1; end assign e=32'({{25{a[7]}},a[7:1]}); endmodule 
