module t(input clk, input [7:0] a, output logic [7:0] y1, y2);
function automatic logic [3:0] f4(input [1:0] x); unique case (x) 0: return 1; 1: return 2; 2: return 4; endcase endfunction assign y1=f4(a[1:0]); always_comb y2=f4(a[3:2]);
endmodule
