module sub1(input i, output o); assign i = 1'b1; assign o = i; endmodule
module t_e16(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] s; always_ff @(posedge clk) s <= a; always_ff @(posedge clk) begin if (a[0]) y <= s; end always_ff @(negedge clk) if (!a[0]) y <= ~s; endmodule //SIM a=1,clk=0;clk=1;clk=0;a=2,clk=1;clk=0 -> y
