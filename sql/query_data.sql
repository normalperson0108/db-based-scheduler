USE final_db_20225248_case01;

SELECT DATE(start_utc) AS peak_date
FROM apple_health_steps
GROUP BY DATE(start_utc)
HAVING SUM(steps_taken) = (
    SELECT MAX(total_steps)
    FROM (
        SELECT SUM(steps_taken) AS total_steps
        FROM apple_health_steps
        GROUP BY DATE(start_utc)
    ) AS daily_summary
);

SELECT web_history.title AS web_title, reddit.title AS post_title, reddit.subreddit
FROM safari_history AS web_history
JOIN reddit_posts AS reddit ON web_history.title = reddit.title
WHERE web_history.url LIKE '%reddit.com%'
ORDER BY web_history.last_visited_utc DESC;

SELECT sent_utc AS time, sender, recipients, message
FROM ios_imessage_sms_mms
WHERE sender LIKE '%Rocco%' OR recipients LIKE '%Rocco%'
ORDER BY time ASC;

SELECT sender AS chat_partner, COUNT(*) AS total_messages
FROM snapchat_chat_messages
WHERE sender != 'chadwickgaming'
GROUP BY chat_partner
HAVING total_messages >= 10;

SELECT msg_utc AS timestamp, sender, message
FROM snapchat_chat_messages
WHERE (sender = 'myai' OR recipients = 'myai')
ORDER BY timestamp ASC;