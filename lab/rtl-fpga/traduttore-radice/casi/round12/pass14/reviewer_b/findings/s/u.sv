module t_u1(input a, output reg [7:0] y, output z); always_comb y = 8'h5a; assign z = a; endmodule
module t_u2(input a, output [7:0] y, output z); assign y = 8'h5a; assign z = a; endmodule
module t_u3(input a, output reg [7:0] y, output z); initial y = 8'h5a; assign z = a; endmodule
module t_u4(input a, output reg [7:0] y, output z); always @* begin y = 0; y[3] = 1; end assign z = a; endmodule
module t_u5(input clk, input a, output reg [7:0] y, output reg z); //CLK clk=2
wire [3:0] k; tie u(k); always @(posedge clk) begin z <= a ^ k[1]; y <= k; end endmodule
module tie(output reg [3:0] o); parameter V = 4'd6; always @(*) o = V; endmodule
module t_u6(input clk, input a, output [7:0] y, output reg z); //CLK clk=2
wire [7:0] y = 8'h33; always @(posedge clk) z <= a; endmodule
module t_u7(input clk, input a, output logic irq, output logic [1:0] resp, output reg z); //CLK clk=2
always @(posedge clk) z <= a; assign {irq, resp} = 3'b010; endmodule
module t_u8(input clk, input a, output logic [3:0] irq, output reg z); //CLK clk=2
always @(posedge clk) z <= a; always @* begin irq[3:1] = '1; irq[0] = z; end endmodule
module t_u9(input a, output reg [7:0] y, output z); supply1 v; wire [2:0] w; assign w[2:1] = 2'b11; always @* y = {w, v}; assign z = a; endmodule
