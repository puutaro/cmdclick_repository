#!/usr/bin/env rust-script

//! ```cargo
//! [dependencies]
//! nom = "7.1.3"
//! ```

use nom::{
    bytes::complete::tag,
    character::complete::{alphanumeric1, char, multispace0},
    error::{Error},
    multi::many0,
    sequence::{delimited, pair},
    IResult,
};

fn main(){
    let t = tag::<&str, &str, Error<_>>("abc")("abc");
     println!("t {t:?}");
    let mut parser_pair = pair(
        tag::<&str, &str, Error<_>>("abc"), 
        tag::<&str, &str, Error<_>>("efg"),
    );
    let parsed_pair = parser_pair("abcefg111");
    println!("parsed_pair {parsed_pair:?}");

    let mut delimited_parser = delimited(
        tag::<&str, &str, Error<_>>("("), 
        tag::<&str, &str, Error<_>>("abc"), 
        tag::<&str, &str, Error<_>>(")"),
    );
    let src_for_deli = "(abc)";
    let deli = delimited_parser(src_for_deli);
    println!("src_for_deli {src_for_deli:?}, deli: {deli:?}");

    let src_for_pas_by_many = "abcccc";
    let pas_by_many = parser(src_for_pas_by_many);
    println!("src_for_pas_by_many: {src_for_pas_by_many:?}, pas_by_many {pas_by_many:?}");

    let src_for_pas_by_many0_parser = "(abc)(abcc)";
    let pas_by_many0_parser = many0_parse::many0_parser(src_for_pas_by_many0_parser);
    println!(
        "src_for_pas_by_many0_parser: {src_for_pas_by_many0_parser:?}\npas_by_many0_parser {pas_by_many0_parser:?}"
    );

    let src_for_fold_many0_parse = "abcabc";
    let fold_many0_parser = fold_many0_parse::parser(src_for_fold_many0_parse);
    println!(
        "src_for_fold_many0_parse: {src_for_fold_many0_parse:?}\nfold_many0_parser {fold_many0_parser:?}"
    );
    let src_for_alpha_pra = "1cabc1c";
    let alpha_pra_parser = alpha_pra::parser(src_for_alpha_pra);
    println!(
        "src_for_alpha_pra: {src_for_alpha_pra:?}\nalpha_pra_parser {alpha_pra_parser:?}"
    );

    let src_for_rseparated_pair_parser = "abc,cba,get";
    let separated_pair_parser = recognize_pra::separated_pair_parser(
        src_for_rseparated_pair_parser
    );
    println!(
        "src_for_rseparated_pair_parser: {src_for_rseparated_pair_parser:?}\nseparated_pair_parserr {separated_pair_parser:?}"
    );

    let src_for_recognize_pra = "abc,cba";
    let recognize_pra_parser = recognize_pra::parser(src_for_recognize_pra);
    println!(
        "src_for_recognize_pra: {src_for_recognize_pra:?}\nrecognize_pra_parser {recognize_pra_parser:?}"
    );
    let src_for_recognize_float_pra = "123.5abc,cba";
    let recognize_float_pra_parser = recognize_float_pra::floating_point(src_for_recognize_float_pra);
    println!(
        "src_for_recognize_float_pra: {src_for_recognize_float_pra:?}\nrecognize_float_pra_parser {recognize_float_pra_parser:?}"
    );
    let src_for_opt_pra = "-123.5abc,cba";
    let opt_pra_parser = opt_pra::parser(src_for_opt_pra);
    println!(
        "src_for_opt_pra: {src_for_opt_pra:?}\nopt_pra_parser {opt_pra_parser:?}"
    );
    let src_for_separated_list0_pra = "abc|abc|cc";
    let separated_list0_pra_parser = separated_list0_pra::parser(src_for_separated_list0_pra);
    println!(
        "src_for_separated_list0_pra: {src_for_separated_list0_pra:?}\nseparated_list0_pra_parser {separated_list0_pra_parser:?}"
    );
}

fn parser(s: &str) -> IResult<&str, Vec<&str>> {
  many0(tag::<&str, &str, Error<_>>("abc"))(s)
}

mod many0_parse {
    use nom::{
        bytes::complete::tag,
        multi::many0,
        sequence::{delimited},
        IResult,
    };
    fn expr(i: &str) -> IResult<&str, &str> {
        print!("i:{} ", i);
        println!("");
        let t = tag("abc")(i);
        println!("t: {t:?}");
        t
    }

    fn right_parn(s: &str) -> IResult<&str, &str> {
        print!("s:{} ", s);
        println!("");
        let t = tag(")")(s);
        println!("t: {t:?}");
        t
    }

    pub fn many0_parser(s: &str) -> IResult<&str, Vec<&str>> {
        many0(
            delimited(
                tag("("), 
                expr, 
                right_parn
            )
        )(s)
    }
}


mod fold_many0_parse {
    use nom::{
        multi::fold_many0,
        bytes::complete::tag,
        IResult,
    };

    pub fn parser(s: &str) -> IResult<&str, Vec<&str>> {
      fold_many0(
        tag("abc"),
        Vec::new,
        |mut acc: Vec<_>, item| {
          acc.push(item);
          acc
        }
      )(s)
    }
}

mod alpha_pra {
    use nom::{
        character::complete::{
            alpha1
        },
        IResult,
    };
    pub fn parser(input: &str) -> IResult<&str, &str> {
        alpha1(input)
    }
}

mod recognize_pra {
    use nom::{
        combinator::recognize,
        character::complete::{char, alpha1},
        sequence::separated_pair,
        IResult,
    };

    pub fn separated_pair_parser(input: &str) ->IResult<&str, (&str, &str)> {
        separated_pair(alpha1, char(','), alpha1)(input)
    }

    pub fn parser(input: &str) -> IResult<&str, &str> {
        let mut parser = recognize(separated_pair(alpha1, char(','), alpha1));
        parser(input)
    }
}

mod recognize_float_pra {
    use nom::{
        number::complete::recognize_float,
        error::{Error},
        IResult,
    };
    pub fn floating_point(s: &str) -> IResult<&str, &str> {
      recognize_float(s)
    }
}

mod opt_pra {
    use nom::{
        Err, IResult,
        character::complete::{char, digit1, one_of},
        combinator::opt,
        error::{Error,ErrorKind},
    };
    pub fn parser(s: &str) -> IResult<&str, String> {
        let (s, sign) = opt(one_of("+-"))(s)?;
        let sign_str = match sign {
            Some(c) => c.to_string(),
            None => String::new(),
        };
        Ok((s, sign_str))
    }
}

mod separated_list0_pra {
    use nom::{
        multi::separated_list0,
        bytes::complete::tag,
        IResult,
        Finish,
    };
    pub fn parser(s: &str) -> IResult<&str, Vec<&str>> {
      let res = separated_list0(tag("|"), tag("abc"))(s)?;
      Ok(res)
    }
}
