// the pad has a wire called `io`; the core has another one with the same name, that is always 0 or 1
module pad(input oe, input d, output i); wire io; assign io = oe ? d : 1'bz; assign i = io; endmodule
module core(input a, output y); wire io; assign io = a; assign y = (io === 1'bz); endmodule
module na(input clk, input [3:0] x, output [1:0] o); pad p(x[0], x[1], o[0]); core c(x[2], o[1]); endmodule
module core2(input a, output y); wire io2; assign io2 = a; assign y = (io2 === 1'bz); endmodule
module nb(input clk, input [3:0] x, output [1:0] o); pad p(x[0], x[1], o[0]); core2 c(x[2], o[1]); endmodule
// pullup in one module, and a wire with the same name without it in another one
module up(input oe, input d, output i); wire sda; pullup(sda); assign sda = oe ? d : 1'bz; assign i = sda; endmodule
module noup(input oe, input d, output i); wire sda; assign sda = oe ? d : 1'bz; assign i = sda; endmodule
module nc(input clk, input [3:0] x, output [1:0] o); up p(x[0], x[1], o[0]); noup c(x[2], x[3], o[1]); endmodule
module nd(input clk, input [3:0] x, output [1:0] o); up p(x[0], x[1], o[0]); assign o[1] = 0; endmodule
module ne(input clk, input [3:0] x, output [1:0] o); noup c(x[2], x[3], o[1]); assign o[0] = 0; endmodule
// two delays
module d1(input clk, input a, output logic q); always @(posedge clk) q <= #1 a; endmodule
