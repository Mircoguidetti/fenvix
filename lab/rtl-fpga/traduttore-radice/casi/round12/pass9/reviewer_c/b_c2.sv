module c2(input clk, rst_n, input [3:0] op, input [7:0] a, b, output logic [7:0] acc, output logic [15:0] r[2], output logic z, output logic [3:0] n);
 logic [7:0] stk[4]; logic [1:0] sp;
 task automatic push(input [7:0] x); stk[sp] <= x; sp <= sp + 1; endtask
 function automatic [7:0] top1(); return stk[sp-2'd1]; endfunction
 always_ff @(posedge clk or negedge rst_n) begin : m
  automatic logic [8:0] t; automatic int cnt = 0;
  if (!rst_n) begin sp <= 0; acc <= 0; r <= '{default:0}; z <= 0; n <= 0; end else begin
   t = {1'b0,a} + {1'b0,b}; 
   priority casez (op) 4'b1???: push(a ^ b); 4'b01??: begin acc <= top1(); sp <= sp - 1; end 4'b001?: {z, acc} <= t; default: begin foreach (r[i]) r[i] <= r[i] + 16'(a) * 16'(i+1); end endcase
   for (int i=0; i<8; i++) begin if (!a[i]) continue; if (b[i]) break; cnt++; end n <= 4'(cnt);
  end end
endmodule
