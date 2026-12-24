//C clk=2
module k_h(input clk, input en, input [3:0] a, output logic [3:0] q); typedef struct packed {logic [1:0] x, y;} t; t r; always_ff @(posedge clk iff en) r.x <= a[1:0]; always_ff @(posedge clk) r.y <= a[3:2]; assign q = r; endmodule
