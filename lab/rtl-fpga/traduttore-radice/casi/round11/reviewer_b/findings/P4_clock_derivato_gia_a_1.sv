//C clk=2
module P4_clock_derivato_gia_a_1(input clk, input d, output [2:0] o);
 reg s0 = 1; reg s3 = 1; wire s1; reg q = 0;
 assign s1 = s0;
 always @(posedge clk) s0 <= d;
 always @(posedge s1) s3 <= ~s3;
 assign o = {s0, s1, s3};
endmodule
