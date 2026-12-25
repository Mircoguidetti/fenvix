module s4(input clk, input byte cmd, input [3:0] ptr, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [8];
 always_ff @(posedge clk) if (cmd == 8'hFF) m[ptr + 1] <= d;
 assign o = m[ptr[2:0]];
endmodule
