module l02(input [2:0] i, input [1:0] op, output logic [31:0] a, output logic [15:0] b, output logic [7:0] c, output logic [70:0] d);
 always_comb begin a = 0; case (op) 0: a = 32'({i, 5'd3} * 12'd77) >> i; 1: a[i*8 +: 8] = {5'd9, i}; 2: a = {<<4{29'd12345, i}}; 3: for (int k = 0; k < 4; k++) if (k > i) a[k*3 +: 3] = i; endcase end
 always_comb begin b = 16'h1234; case (op) 0: b[i +: 4] = ~b[3:0]; 1: b = 16'(b[i*4 +: 4]); 2: b[i*4 +: 8] = {i, 5'd3}; 3: b = 16'(b >> (i * 5)) ^ 16'(b[i]); endcase end
 always_comb begin c = 8'h5a; case (op) 0: c = c[i] ? 8'(c / i) : 8'(c % i); 1: c = 8'($signed(3'(i)) * 5) ^ 8'(c << i); 2: c = 8'($signed(c) >>> i) + 8'($countones(i)); 3: c = 8'({3{i}}) ^ 8'($onehot(i)); endcase end
 always_comb begin d = '0; case (op) 0: d[i*10 +: 9] = {3{i}}; 1: d = {71{i[0]}} ^ 71'(i); 2: d = 71'($signed({i, 60'd0}) >>> i); 3: d = {i, 65'd0, i} - 71'(op) * 71'(i); endcase end
endmodule
