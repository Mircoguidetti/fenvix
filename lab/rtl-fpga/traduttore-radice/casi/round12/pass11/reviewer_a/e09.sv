module e09u(input signed [7:0] a, input signed [7:0] b, input [1:0] op, output logic signed [31:0] y);
 always_comb begin y = 0; case (op)
   2'd0: y = $signed({a, 24'd0}) / 32'(b);
   2'd1: y = 32'(a) * 32'(b);
   2'd2: y = 32'(a) - 32'(b);
   2'd3: if (a > b) y = 32'(a); else y = 32'(b) + 32'sd1;
 endcase end
endmodule
module e09(input signed [7:0] a, b, input signed [3:0] c, input [1:0] op, output signed [31:0] y, z);
 e09u full(.a(a), .b(b), .op(op), .y(y));
 e09u half(.a({c, 4'd0}), .b({{6{c[0]}}, c[1], c[0]}), .op(op), .y(z));
endmodule
