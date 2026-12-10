module scoring(
 input logic clk,reset,start_round,score_round,
 input logic [1:0] bet_select,reel1,reel2,reel3,reel4,
 output logic [13:0] credits, output logic [5:0] bet,
 output logic can_spin,win,jackpot);
 logic [5:0] locked_bet;
 logic [10:0] payout;
 logic [14:0] new_balance;
 logic four_match,three_match;
 always_comb begin
   case(bet_select)
     0: bet=5; 1: bet=10; 2: bet=20; 3: bet=50;
     default: bet=10;
   endcase
 end
 assign can_spin=credits>=bet;
 assign four_match=(reel1==reel2)&&(reel2==reel3)&&(reel3==reel4);
 assign three_match=((reel1==reel2)&&(reel1==reel3))||
 ((reel1==reel2)&&(reel1==reel4))||((reel1==reel3)&&(reel1==reel4))||
 ((reel2==reel3)&&(reel2==reel4));
 always_comb begin
   payout=0;
   if(four_match) case(reel1)
     0: payout=locked_bet*5; 1: payout=locked_bet*5;
     2: payout=locked_bet*5; 3: payout=locked_bet*20;
     default: payout=0;
   endcase
   else if(three_match) payout=locked_bet*2;
 end
 assign new_balance={1'b0,credits}+payout;
 always_ff @(posedge clk) begin
   if(reset) begin credits<=100; locked_bet<=10; win<=0; jackpot<=0; end
   else if(start_round&&can_spin) begin locked_bet<=bet; credits<=credits-bet; win<=0; jackpot<=0; end
   else if(score_round) begin
     win<=payout!=0; jackpot<=four_match&&(reel1==2'b11);
     if(new_balance>9999) credits<=9999;
     else credits<=new_balance[13:0];
   end
 end
endmodule
