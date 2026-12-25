module f3(input clk, we, clr, input [2:0] wa, i, j, input [7:0] d, output logic [39:0] sad, output logic [47:0] tag, output logic [31:0] ad);
 logic [7:0] m[8]; always_ff @(posedge clk) if (we) m[wa] <= d;
 assign ad = m[i] > m[j] ? m[i] - m[j] : m[j] - m[i];
 always_ff @(posedge clk) if (clr) sad <= 0; else sad <= sad + 40'(ad);
 assign tag = {16'(d), ad};
endmodule
