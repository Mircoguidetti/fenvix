// verilator lint_off DECLFILENAME
// verilator lint_off STMTDLY
// verilator lint_off BLKSEQ

module tb; logic clk; logic [7:0] d; logic [7:0] q; wa u(.clk,.d,.q); 
initial begin clk=0; d=3; repeat(4) begin #5; clk=1; #5; clk=0; d=d+7; $display("q=%h",q); end  $finish; end endmodule
