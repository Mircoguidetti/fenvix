//C clk=2
module a_kw(input clk, input [7:0] register, input \new , input friend, output reg [7:0] template, output delete, output [3:0] \private );
 always @(posedge clk) if (friend) template <= register + 1;
 assign delete = ^template & \new ; assign \private = template[3:0];
endmodule
