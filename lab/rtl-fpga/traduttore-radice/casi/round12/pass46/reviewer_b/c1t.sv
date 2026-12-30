module tb; logic [7:0] y; longint z; wire [7:0] w, g; int z2; c1 u(y,z,w,z2); c2 v(y,g);
initial begin for (int i=128;i<136;i++) begin y=i; #1 $display("y=%0d z=%0d z2=%0d w=%b g=%b", y,z,z2,w,g); end end endmodule
