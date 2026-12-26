module a4(output [15:0] y, z);
 localparam logic [8:1] EN = 8'hff; localparam logic K = EN[0];
 if (K) assign y = 1; else assign y = 2;
 localparam int L = K ? 1 : 2; assign z = L;
endmodule
