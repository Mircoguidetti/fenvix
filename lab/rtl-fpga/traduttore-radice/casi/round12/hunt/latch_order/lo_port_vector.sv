module lv(input en, input [7:0] d, output logic [7:0] q); always_latch if (en) q = d; endmodule
module lo_port_vector(input clk, input e, f, input [7:0] d, output [16:0] w); assign w[16] = e & f; lv u(w[16], d, w[7:0]); lv v(~w[16], w[7:0], w[15:8]); endmodule
