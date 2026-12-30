// byte-enable RAMs true dual port write-first / read-first, two clocks on ports, ROM by function
module tdp #(parameter AW = 4, NB = 4) (input ca, cb, input [NB-1:0] wa, wb, input ea, eb, input [AW-1:0] aa, ab, input [8*NB-1:0] da, db, output reg [8*NB-1:0] qa, qb);
  reg [8*NB-1:0] m [0:(1<<AW)-1]; integer i;
  always @(posedge ca) if (ea) begin qa <= m[aa]; for (i = 0; i < NB; i = i + 1) if (wa[i]) begin m[aa][i*8 +: 8] <= da[i*8 +: 8]; qa[i*8 +: 8] <= da[i*8 +: 8]; end end
  integer j; always @(posedge cb) if (eb) begin for (j = 0; j < NB; j = j + 1) if (wb[j]) m[ab][8*j+7 -: 8] <= db[8*j+7 -: 8]; qb <= m[ab]; end
endmodule
module b08 (input ca, cb, input [3:0] wa, wb, input ea, eb, input [3:0] aa, ab, input [31:0] da, db, output [31:0] qa, qb, output reg [7:0] s);
  tdp u (.*); 
  function automatic [7:0] rom(input [3:0] k); reg [7:0] t [0:15]; begin for (int i = 0; i < 16; i++) t[i] = 8'(i * i * 7 + 3); rom = t[k]; end endfunction
  always @(posedge ca) s <= rom(aa) ^ rom(ab ^ 4'hf);
endmodule
