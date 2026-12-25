// uso comune: confronto senza segno scritto con il prestito, combinato con un segnale di abilitazione
module t(input clk, input [63:0] a, b, input inv, en, input [7:0] d, output logic [7:0] y, output logic taken);
 logic [64:0] diff; logic ltu;
 always_comb begin diff = {1'b0,a} - {1'b0,b}; ltu = diff[64]; end
 always_ff @(posedge clk) begin if (en && (ltu ^ inv)) y <= d; taken <= ltu ^ inv; end
endmodule
