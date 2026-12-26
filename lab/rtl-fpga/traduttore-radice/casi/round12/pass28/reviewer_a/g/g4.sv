//C clk=2
module g4(input clk, input [15:0] a, output logic [7:0] y, z, w, u);
 typedef struct packed {logic [2:0] h; logic [4:0] l;} t; t s; assign s = a[7:0];
 localparam int K [3] = '{1, 4, 6};
 assign y = s.l[K[1] +: 4]; assign z = s[$clog2(100) -: 3]; assign w = s[K[2] +: 4]; assign u = s.h[$bits(t)/4 +: 3];
endmodule
