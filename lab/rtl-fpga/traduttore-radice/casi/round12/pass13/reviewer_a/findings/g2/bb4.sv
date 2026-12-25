module bb4(input clk, input [3:0] a, input [31:0] d, output logic [31:0] y);
 logic [4:0] wp=0; logic [31:0] m [0:5];
 always_ff @(posedge clk) begin wp <= wp + 1; if (wp < 6) m[wp] <= d; else wp <= 0; y <= m[a[2:0]]; end
endmodule
