module c05m(input clk, we, input [6:0] a, r, input [3:0] be, input [31:0] d, output logic [31:0] q); // write through, byte masks
logic [31:0] m [100]; logic [31:0] mk; always_comb for (int i = 0; i < 4; i++) mk[8*i +: 8] = {8{be[i]}}; always_ff @(posedge clk) begin if (we) m[a] <= (m[a] & ~mk) | (d & mk); q <= we && a == r ? (m[r] & ~mk) | (d & mk) : m[r]; end endmodule
