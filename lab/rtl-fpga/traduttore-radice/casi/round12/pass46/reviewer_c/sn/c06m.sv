module c06m(input clk, we, input [9:0] a, input [7:0] d, output logic [7:0] q); // narrow write, wide memory with a shift of address
logic [31:0] m [256]; logic [9:0] ar; always_ff @(posedge clk) begin if (we) case (a[1:0]) 0: m[a[9:2]][7:0] <= d; 1: m[a[9:2]][15:8] <= d; 2: m[a[9:2]][23:16] <= d; 3: m[a[9:2]][31:24] <= d; endcase ar <= a; end assign q = m[ar[9:2]] >> {ar[1:0], 3'b0}; endmodule
