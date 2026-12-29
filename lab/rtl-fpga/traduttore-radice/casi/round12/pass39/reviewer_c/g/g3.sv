// two writers of clocked part (two always_ff on two clocks), wire written by two assigns, one bit clocked by negedge
module g3(input clk, input ck2, input [9:0] a, output [9:0] o, output logic p);
 logic [9:0] v; assign v[0]=a[0]; assign v[5]=v[4]&a[5];
 always_ff @(posedge clk) v[4:1]<=v[3:0]+a[4:1]; always_ff @(posedge ck2) v[8:6]<=v[7:5]; always_ff @(negedge clk) v[9]<=^v;
 assign o=v; always_ff @(posedge ck2) p<=^v[9:3];
endmodule
