// data gated by valid, enum in packed array, wildcard case with ranges
module g03 (input logic clk, rst_n, input logic [11:0] op, input logic [31:0] a, b, output logic [31:0] y, output logic ill);
 typedef enum logic [3:0] {ADD=4'h1, SUB, SHL, MAC=4'h8, CLZ, POP, REV, XXX='x} op_t; op_t d; logic [31:0] acc;
 always_comb begin ill=1'b0; case (op) inside 12'b0000_????_0001, 12'h0f3: d=ADD; [12'h100:12'h17f]: d=SUB; 12'h2??: d=SHL; 12'b01??_0000_1111: d=MAC; [12'h800:12'h8ff], 12'hfff: d=CLZ; 12'hA00: d=POP; 12'hB0?: d=REV; default: begin d=ADD; ill=1'b1; end endcase end
 function automatic logic [5:0] clz(input logic [31:0] x); for (int i=31;i>=0;i--) if (x[i]) return 6'(31-i); return 6'd32; endfunction
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin y<='0; acc<='0; end else unique case (d) ADD: y<=a+b; SUB: y<=a-b; SHL: y<=a<<b[4:0]; MAC: begin acc<=acc+a*b; y<=acc; end CLZ: y<=32'(clz(a)); POP: y<=32'($countones(a)); REV: y<={<<{a}}; default:; endcase
endmodule
