module w2(input logic clk, input logic [15:0] d, input logic we, input logic [3:0] a, output logic [7:0] dq, output logic dqs, output logic [7:0] rd);
 // uscita DDR: due meta' nello stesso periodo
 logic [15:0] r; logic v; logic [7:0] m[16]; always_ff @(posedge clk) begin r<=d; v<=we; if (we) m[a]<=d[7:0]; rd<=m[a]; end
 assign dq = clk ? r[15:8] : r[7:0]; assign dqs = clk & v;
endmodule
