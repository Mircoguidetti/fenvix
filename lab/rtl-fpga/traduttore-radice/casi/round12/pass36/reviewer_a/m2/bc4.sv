module sb #(parameter type T=logic)(input logic clk, input T a, output T y); T r[2]; always_ff @(posedge clk) begin r[0]<=a; r[1]<=r[0]; end assign y=r[1]; endmodule
module bc4(input logic clk, input logic [7:0] a, output logic [7:0] q); typedef struct packed {logic [3:0] x,y;} p_t; p_t i,o; assign i=a; sb #(p_t) u(.clk,.a(i),.y(o)); assign q={o.y,o.x}; endmodule
