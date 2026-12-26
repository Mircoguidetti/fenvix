// w2 initial table: right
module t(input [3:0] a, output logic [7:0] g, h); logic [7:0] ROM [16]; function automatic logic [7:0] seg(input logic [3:0] x); casez (x) 4'b000?: seg = 8'h3f; 4'b001?: seg = 8'h06; 4'b01??: seg = 8'h5b; default: seg = 8'h4f; endcase endfunction initial for (int i = 0; i < 16; i++) ROM[i] = seg(i[3:0]); assign g = ROM[a]; always_comb h = seg(a); endmodule
