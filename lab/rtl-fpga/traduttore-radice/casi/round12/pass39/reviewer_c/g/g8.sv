// latch part + reg part + wire part of the same packed vector
module g8(input clk, input en, input [5:0] a, output [5:0] o);
 logic [5:0] v; assign v[1:0]=a[1:0]^v[5:4]; always_latch if (en&~clk) v[3:2]=a[3:2]&v[1:0]; always_ff @(posedge clk) v[5:4]<=v[3:2]+a[5:4]; assign o=v;
endmodule
