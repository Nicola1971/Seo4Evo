/**
 * DynamicDescription
 *
 * DynamicDescription 1.0.4
 *
 * @category	snippet
 * @internal	@modx_category Seo4Evo
 * @version     1.0.4
 * @author      Author: James Ehly http://www.devtrench.com/
 * @license 	http://www.gnu.org/copyleft/gpl.html GNU Public License (GPL)
 * @internal @installset base, sample  
 */
//<?php
/**
 * Snippet Name: DynamicDescription
 * Snippet URI: http://www.devtrench.com/modx-dynamic-description-snippet/
 * Description: Creates a dynamic description of the first $n words in
 *              $content.  This started as a way to create a dynamic
 *              meta description, but could be used anywhere where a
 *              simple description is needed. Can be used multiple times
 *              on a single page.
 * Version: 1.0.4 (PHP 8.x compatibility, &escape parameter)
 * Author: James Ehly
 * Author URI: http://www.devtrench.com/
 *             http://www.ehlydesign.com/
 */

/**
 * Copyright (C) 2007 James Ehly
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA
 *
 */

/**
 * Installation:
 *
 * Just copy this code into a new Snippet and name it DynamicDescription
 * Nothin' to it :)
 *
 */

/**
 * Usage:
 *
 * <META NAME="description" CONTENT="[[DynamicDescription]]">
 *
 * The above example is a typical way to use this snippet. This creates
 * a dynamic description of the first 25 words of the document content.
 * The meta tag and snippet call should be placed in the <head> portion
 * of your template.
 *
 * [[DynamicDescription? &descriptionTV=`MetaDescription`]]
 *
 * The above example creates a dynamic description of the MetaDescription
 * template variable. If MetaDescription is empty it will default to the
 * document content.  This is useful for the meta description tag, where
 * most documents can draw from the document content for a dynamic
 * description. You can use the template variable for pages comprised of
 * snippets and chunks only (like a blog page that only calls the ditto
 * snippet)
 *
 * [[DynamicDescription? &descriptionTV=`MetaDescription` &id=`39` &maxWordCount=`30`]]
 *
 * The above example creates a dynamic description of the MetaDescription
 * template variable for the document with an id of 39. If that is
 * empty then it will default to the content of that document. This also
 * changes the maxWordCount to 30.
 *
 * <meta name="description" content="[[DynamicDescription? &descriptionTV=`MetaDescription` &escape=`1`]]">
 *
 * The above example returns text that is safe inside an HTML attribute
 * (see &escape below). Seo4Evo calls the snippet this way.
 *
 */

/* Parameters */

/**
 * &maxWordCount
 * integer (25)
 * Sets the maximum word count of the description, default is 25 words
 */
$maxWordCount = (isset($maxWordCount) && is_numeric($maxWordCount) && (int)$maxWordCount > 0) ? (int)$maxWordCount : 25;

/**
 * &id
 * integer ($modx->documentObject['id'])
 * the id of the page you want a description for, defaults to the
 * current page.
 */
$id = (isset($id) && is_numeric($id) && (int)$id > 0) ? (int)$id : (int)($modx->documentObject['id'] ?? $modx->documentIdentifier);

/**
 * &descriptionTV
 * string ('')
 * The name of a template variable you've set up for the description.
 * If you have a separate template variable set up for a description
 * you write in, set that with this parameter.  If the parameter ends
 * up being empty, it will default back to the content. If it is not
 * empty then it will display the value of the TV and stop processing.
 * In other words, it will print it just as you typed it.
 */
$descriptionTvName = isset($descriptionTV) ? trim((string)$descriptionTV) : '';
$descriptionTV = '';
if ($descriptionTvName !== '') {
  // getTemplateVarOutput() restituisce false se la TV non è assegnata al template
  $descriptionTvArray = $modx->getTemplateVarOutput($descriptionTvName, $id);
  if (is_array($descriptionTvArray) && isset($descriptionTvArray[$descriptionTvName])) {
    $descriptionTV = (string)$descriptionTvArray[$descriptionTvName];
  }
}

/**
 * &escape
 * 0 | 1 (0)
 * 0 = original behaviour (quotes and apostrophes are removed, output not escaped).
 * 1 = output safe for an HTML attribute: apostrophes and quotes are kept and
 *     & < > " ' are converted with htmlspecialchars (accented letters are left as they are).
 *     The TV value is escaped too, without double-encoding existing entities.
 *     MODX tags in the TV value are kept (e.g. [(site_name)]); in the text taken from
 *     the content, decoded [ ] { } ` are encoded so they can't become MODX tags.
 */
$escape = !empty($escape) && $escape !== '0' && $escape !== 'false';
$charset = (string)($modx->config['modx_charset'] ?? 'UTF-8');
if ($charset === '') $charset = 'UTF-8';


/* Snippet Code */

/**
 * Function: getDynaDescription()
 * Returns:  A string of text ready to be placed in a meta description tag
 */
if (!function_exists('getDynaDescription')) {
  function getDynaDescription($text='',$excerpt_length=25)
  {
    global $modx;
    $text = (string)$text;
    $excerpt_length = max(1, (int)$excerpt_length);
    $text = str_replace(']]>', ']]&gt;', $text);
    /* remove line breaks */
    $text = str_replace("\n",' ',$text);
    $text = str_replace("\r",' ',$text);
    /* remove entity chars */
    $text = html_entity_decode($text,ENT_QUOTES|ENT_HTML5,'UTF-8');
	$text = str_replace(array('"',"'"),'',$text);	
    /* remove special MODx tags - chunks, snippets, etc.
     * If we don't do this they'll end up expanded in the description.
     */
    $text = $modx->stripTags($text);
    /* remove empty spaces */
    $text= preg_replace('|\s+|', ' ', $text);
    $words = preg_split ("/\s+/", $text,$excerpt_length+1);
    if (count($words) > $excerpt_length) {
      array_pop($words);
      array_push($words, '...');
      $text = implode(' ', $words);
    }
    return trim(stripslashes(htmlentities($text)));
  }
}
/**
 * Function: getDynaDescriptionEscaped() - used with &escape=`1`
 * Returns:  A string of text escaped for an HTML attribute
 */
if (!function_exists('getDynaDescriptionEscaped')) {
  function getDynaDescriptionEscaped($text='',$excerpt_length=25,$charset='UTF-8')
  {
    global $modx;
    $text = (string)$text;
    $excerpt_length = max(1, (int)$excerpt_length);
    $text = str_replace(array("\r","\n"),' ',$text);
    /* keep a space between block elements, so "</p><p>" doesn't join two words */
    $text = preg_replace('~<(br|hr|/p|/div|/li|/h[1-6]|/td|/th|/tr|/blockquote)\b[^>]*>~i', '$0 ', $text);
    /* remove HTML and MODX tags BEFORE decoding entities:
     * an escaped "&lt;20%&gt;" in the content is text, not a tag */
    $text = $modx->stripTags($text);
    $text = html_entity_decode($text,ENT_QUOTES|ENT_HTML5,$charset);
    /* remove empty spaces */
    $collapsed = preg_replace('/\s+/u', ' ', $text);
    $text = ($collapsed !== null) ? $collapsed : preg_replace('/\s+/', ' ', $text);
    $text = trim((string)$text);
    $words = preg_split ("/\s+/", $text,$excerpt_length+1);
    if (count($words) > $excerpt_length) {
      array_pop($words);
      array_push($words, '...');
      $text = implode(' ', $words);
    }
    $text = htmlspecialchars($text, ENT_QUOTES|ENT_SUBSTITUTE|ENT_HTML401, $charset);
    /* decoded brackets must not become MODX tags when the parser processes the output */
    return str_replace(array('[',']','{','}','`'), array('&#91;','&#93;','&#123;','&#125;','&#96;'), $text);
  }
}
if (!empty($descriptionTV)) {
  // if the $descriptionTV is not empty then we just print it with
  // no extra processing, it's up to you to manage your description
  // (with &escape=`1` it is only made safe for an HTML attribute)
  echo $escape ? htmlspecialchars($descriptionTV, ENT_QUOTES|ENT_SUBSTITUTE|ENT_HTML401, $charset, false) : $descriptionTV;
} else {
  // for everyone else that is lazy, just grab it from the content, yeah!
  $doc = $modx->getDocument($id,'content');
  $content = is_array($doc) ? (string)($doc['content'] ?? '') : '';
  echo $escape ? getDynaDescriptionEscaped($content,$maxWordCount,$charset) : getDynaDescription($content,$maxWordCount);
}
?>
