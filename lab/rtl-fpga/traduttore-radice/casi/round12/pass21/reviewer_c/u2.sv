// a decoder: 16 bit instructions have 2 bits, the others 3; no other form
module dec(input clk, input [3:0] x, output logic [1:0] o, output logic [1:0] right);
 always_comb unique if (x[1:0] == 2'b01) o = 1; else if (x[2:0] == 3'b101) o = 2; else o = 0;
 always_comb if (x[1:0] == 2'b01) right = 1; else if (x[2:0] == 3'b101) right = 2; else right = 0;
endmodule
interface req_if; logic valid; logic [1:0] id; endinterface
module arb(req_if a, req_if b, output logic [1:0] o, output logic [1:0] right);
 always_comb unique if (a.id == 2'd1) o = 1; else if (b.id == 2'd2) o = 2; else o = 0;
 always_comb if (a.id == 2'd1) right = 1; else if (b.id == 2'd2) right = 2; else right = 0;
endmodule
module two(input clk, input [3:0] x, output logic [1:0] o, output logic [1:0] right);
 req_if a(); req_if b(); assign a.id = x[1:0]; assign b.id = x[3:2]; arb k(a, b, o, right);
endmodule
module fun(input clk, input [3:0] x, output logic [1:0] o, output logic [1:0] right);
 function automatic logic odd(input [3:0] v); return ^v; endfunction
 function automatic logic all1(input [3:0] v); return &v; endfunction
 always_comb unique if (odd(x)) o = 1; else if (!all1(x)) o = 2; else o = 0;
 always_comb if (odd(x)) right = 1; else if (!all1(x)) right = 2; else right = 0;
endmodule
module bits_(input clk, input [3:0] x, output logic [1:0] o, output logic [1:0] right);
 always_ff @(posedge clk) begin unique if (x[3:0] >= 4'd8) o <= 1; else if (x[2:0] == 3'd2) o <= 2; else o <= 0; end
 always_ff @(posedge clk) begin if (x[3:0] >= 4'd8) right <= 1; else if (x[2:0] == 3'd2) right <= 2; else right <= 0; end
endmodule
